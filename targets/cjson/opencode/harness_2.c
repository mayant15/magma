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

    int ret = 0;
    switch (driverIndex % 2) {
        case 0:
            ret = LLVMFuzzerTestOneInput_0(remainData, remainSize);
            break;
        case 1:
            ret = LLVMFuzzerTestOneInput_1(remainData, remainSize);
            break;
        default:
            return 0;
    }
    __AFL_LEAK_CHECK();
    return ret;
}
