#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <QuartzCore/QuartzCore.h>
#include <unistd.h>

static NSString *const source =
    @"#include <metal_stdlib>\n"
     "#include <MetalPerformancePrimitives/MetalPerformancePrimitives.h>\n"
     "using namespace metal; using namespace mpp::tensor_ops;\n"
     "kernel void multiply(uint2 tile [[threadgroup_position_in_grid]], "
     "tensor<device half, dextents<int, 2>> a, tensor<device half, dextents<int, 2>> b, "
     "tensor<device half, dextents<int, 2>> c) {\n"
     "    auto left = a.slice<dynamic_extent, 64>(0, 64 * tile.y);\n"
     "    auto right = b.slice<64, dynamic_extent>(64 * tile.x, 0);\n"
     "    auto result = c.slice<64, 64>(64 * tile.x, 64 * tile.y);\n"
     "    constexpr auto descriptor = matmul2d_descriptor(64, 64, dynamic_length_v<int>);\n"
     "    matmul2d<descriptor, execution_simdgroups<4>> operation;\n"
     "    auto values = operation.get_destination_cooperative_tensor<decltype(left), decltype(right), half>();\n"
     "    operation.run(left, right, values); values.store(result);\n"
     "}\n";

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        if (argc != 2) return 1;
        const double duration = atof(argv[1]);
        const NSInteger side = 3072;
        const NSInteger dimensions[] = {side, side}, origin[] = {0, 0}, strides[] = {1, side};
        id<MTLDevice> device = MTLCreateSystemDefaultDevice();
        id<MTL4CommandQueue> queue = [device newMTL4CommandQueue];
        id<MTL4CommandAllocator> allocator = [device newCommandAllocator];
        id<MTLSharedEvent> event = [device newSharedEvent];
        NSError *error = nil;
        MTLCompileOptions *options = [MTLCompileOptions new];
        options.languageVersion = MTLLanguageVersion4_0;
        id<MTLLibrary> library = [device newLibraryWithSource:source options:options error:&error];
        id<MTLFunction> fn = [library newFunctionWithName:@"multiply"];
        id<MTLComputePipelineState> pipeline = fn ? [device newComputePipelineStateWithFunction:fn error:&error] : nil;
        MTL4ArgumentTableDescriptor *argumentDescriptor = [MTL4ArgumentTableDescriptor new];
        argumentDescriptor.maxBufferBindCount = 3;
        id<MTL4ArgumentTable> arguments = [device newArgumentTableWithDescriptor:argumentDescriptor error:&error];
        id<MTLResidencySet> residency = [device newResidencySetWithDescriptor:[MTLResidencySetDescriptor new] error:&error];
        if (!queue || !allocator || !event || !pipeline || !arguments || !residency) {
            NSLog(@"Metal-4-TensorOps sind nicht verfügbar. %@", error);
            return 2;
        }

        MTLTensorDescriptor *descriptor = [MTLTensorDescriptor new];
        descriptor.dimensions = [[MTLTensorExtents alloc] initWithRank:2 values:dimensions];
        descriptor.dataType = MTLTensorDataTypeFloat16;
        descriptor.usage = MTLTensorUsageCompute;
        descriptor.storageMode = MTLStorageModeShared;
        MTLTensorExtents *start = [[MTLTensorExtents alloc] initWithRank:2 values:origin];
        MTLTensorExtents *layout = [[MTLTensorExtents alloc] initWithRank:2 values:strides];
        _Float16 *values = malloc(side * side * sizeof(*values));
        if (!values) return 3;
        for (NSInteger i = 0; i < side * side; ++i) values[i] = (_Float16)((i % 13) / 128.0f);
        NSMutableArray<id<MTLTensor>> *tensors = [NSMutableArray array];
        for (NSUInteger i = 0; i < 3; ++i) {
            id<MTLTensor> tensor = [device newTensorWithDescriptor:descriptor error:&error];
            if (!tensor) {
                NSLog(@"GPU-Tensor konnte nicht erstellt werden. %@", error);
                free(values);
                return 4;
            }
            if (i < 2) [tensor replaceSliceOrigin:start sliceDimensions:descriptor.dimensions withBytes:values strides:layout];
            [tensors addObject:tensor];
            [residency addAllocation:tensor];
            [arguments setResource:tensor.gpuResourceID atBufferIndex:i];
        }
        free(values);
        [residency commit];

        NSString *gate = NSProcessInfo.processInfo.environment[@"THERMALATLAS_LOAD_GATE"];
        if (gate) {
            if (![[NSData data] writeToFile:[gate stringByAppendingPathComponent:@"gpu.ready"] atomically:YES]) return 5;
            NSString *startFile = [gate stringByAppendingPathComponent:@"start"];
            const double timeout = CACurrentMediaTime() + 90;
            while (![NSFileManager.defaultManager fileExistsAtPath:startFile]) {
                if (CACurrentMediaTime() >= timeout) return 5;
                usleep(20000);
            }
        }
        printf("GPU-TensorOps laufen jetzt für %.0f Sekunden.\n", duration);
        fflush(stdout);

        const double end = CACurrentMediaTime() + duration;
        uint64_t count = 0;
        while (CACurrentMediaTime() < end) {
            @autoreleasepool {
                id<MTL4CommandBuffer> command = [device newCommandBuffer];
                [command beginCommandBufferWithAllocator:allocator];
                [command useResidencySet:residency];
                id<MTL4ComputeCommandEncoder> encoder = [command computeCommandEncoder];
                [encoder setComputePipelineState:pipeline];
                [encoder setArgumentTable:arguments];
                [encoder dispatchThreadgroups:MTLSizeMake(side / 64, side / 64, 1)
                         threadsPerThreadgroup:MTLSizeMake(pipeline.threadExecutionWidth * 4, 1, 1)];
                [encoder endEncoding];
                [command endCommandBuffer];
                [queue commit:&command count:1];
                [queue signalEvent:event value:++count];
                if (![event waitUntilSignaledValue:count timeoutMS:3000]) return 6;
                [allocator reset];
            }
        }
        printf("GPU-TensorOps beendet. %llu Matrixmultiplikationen abgeschlossen.\n", count);
        return count == 0 ? 7 : 0;
    }
}
