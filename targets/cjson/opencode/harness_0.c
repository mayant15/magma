// This is the entry point merging 2 fuzz drivers:
// cjson_read_fuzzer.c -> 0
// cjson_utils_fuzzer.c -> 1
// 
#include <stdint.h>
#include <stddef.h>
#include <string.h>

// Declarations of all merged LLVMFuzzerTestOneInput functions
int LLVMFuzzerTestOneInput_0(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_1(const uint8_t *Data, size_t Size);

int LLVMFuzzerTestOneInput(const uint8_t *Data, size_t Size) {
    // Driver selector
    if (Size < 4) {
        return 0;
    }
    unsigned int driverIndex = 0;
    memcpy(&driverIndex, Data, 4);

    const uint8_t *remainData = Data + 4;
    size_t remainSize = Size - 4;
    if (remainSize == 0) {
        return 0;
    }

    switch (driverIndex % 2) {
        case 0:
            return LLVMFuzzerTestOneInput_0(remainData, remainSize);
        case 1:
            return LLVMFuzzerTestOneInput_1(remainData, remainSize);
        default:
            return 0;
    }
}
