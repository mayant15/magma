// This is the entry point merging 37 fuzz drivers:
// fuzz_driver_10.c -> 0
// fuzz_driver_11.c -> 1
// fuzz_driver_12.c -> 2
// fuzz_driver_13.c -> 3
// fuzz_driver_14.c -> 4
// fuzz_driver_15.c -> 5
// fuzz_driver_16.c -> 6
// fuzz_driver_17.c -> 7
// fuzz_driver_18.c -> 8
// fuzz_driver_19.c -> 9
// fuzz_driver_1.c -> 10
// fuzz_driver_20.c -> 11
// fuzz_driver_21.c -> 12
// fuzz_driver_22.c -> 13
// fuzz_driver_23.c -> 14
// fuzz_driver_24.c -> 15
// fuzz_driver_25.c -> 16
// fuzz_driver_26.c -> 17
// fuzz_driver_27.c -> 18
// fuzz_driver_28.c -> 19
// fuzz_driver_29.c -> 20
// fuzz_driver_2.c -> 21
// fuzz_driver_30.c -> 22
// fuzz_driver_31.c -> 23
// fuzz_driver_32.c -> 24
// fuzz_driver_33.c -> 25
// fuzz_driver_34.c -> 26
// fuzz_driver_35.c -> 27
// fuzz_driver_36.c -> 28
// fuzz_driver_37.c -> 29
// fuzz_driver_3.c -> 30
// fuzz_driver_4.c -> 31
// fuzz_driver_5.c -> 32
// fuzz_driver_6.c -> 33
// fuzz_driver_7.c -> 34
// fuzz_driver_8.c -> 35
// fuzz_driver_9.c -> 36
// 
#include <stdint.h>
#include <stddef.h>
#include <string.h>

// Declarations of all merged LLVMFuzzerTestOneInput functions
int LLVMFuzzerTestOneInput_0(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_1(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_2(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_3(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_4(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_5(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_6(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_7(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_8(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_9(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_10(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_11(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_12(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_13(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_14(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_15(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_16(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_17(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_18(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_19(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_20(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_21(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_22(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_23(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_24(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_25(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_26(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_27(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_28(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_29(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_30(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_31(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_32(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_33(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_34(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_35(const uint8_t *Data, size_t Size);
int LLVMFuzzerTestOneInput_36(const uint8_t *Data, size_t Size);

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
    switch (driverIndex % 37) {
        case 0:
            ret = LLVMFuzzerTestOneInput_0(remainData, remainSize);
            break;
        case 1:
            ret = LLVMFuzzerTestOneInput_1(remainData, remainSize);
            break;
        case 2:
            ret = LLVMFuzzerTestOneInput_2(remainData, remainSize);
            break;
        case 3:
            ret = LLVMFuzzerTestOneInput_3(remainData, remainSize);
            break;
        case 4:
            ret = LLVMFuzzerTestOneInput_4(remainData, remainSize);
            break;
        case 5:
            ret = LLVMFuzzerTestOneInput_5(remainData, remainSize);
            break;
        case 6:
            ret = LLVMFuzzerTestOneInput_6(remainData, remainSize);
            break;
        case 7:
            ret = LLVMFuzzerTestOneInput_7(remainData, remainSize);
            break;
        case 8:
            ret = LLVMFuzzerTestOneInput_8(remainData, remainSize);
            break;
        case 9:
            ret = LLVMFuzzerTestOneInput_9(remainData, remainSize);
            break;
        case 10:
            ret = LLVMFuzzerTestOneInput_10(remainData, remainSize);
            break;
        case 11:
            ret = LLVMFuzzerTestOneInput_11(remainData, remainSize);
            break;
        case 12:
            ret = LLVMFuzzerTestOneInput_12(remainData, remainSize);
            break;
        case 13:
            ret = LLVMFuzzerTestOneInput_13(remainData, remainSize);
            break;
        case 14:
            ret = LLVMFuzzerTestOneInput_14(remainData, remainSize);
            break;
        case 15:
            ret = LLVMFuzzerTestOneInput_15(remainData, remainSize);
            break;
        case 16:
            ret = LLVMFuzzerTestOneInput_16(remainData, remainSize);
            break;
        case 17:
            ret = LLVMFuzzerTestOneInput_17(remainData, remainSize);
            break;
        case 18:
            ret = LLVMFuzzerTestOneInput_18(remainData, remainSize);
            break;
        case 19:
            ret = LLVMFuzzerTestOneInput_19(remainData, remainSize);
            break;
        case 20:
            ret = LLVMFuzzerTestOneInput_20(remainData, remainSize);
            break;
        case 21:
            ret = LLVMFuzzerTestOneInput_21(remainData, remainSize);
            break;
        case 22:
            ret = LLVMFuzzerTestOneInput_22(remainData, remainSize);
            break;
        case 23:
            ret = LLVMFuzzerTestOneInput_23(remainData, remainSize);
            break;
        case 24:
            ret = LLVMFuzzerTestOneInput_24(remainData, remainSize);
            break;
        case 25:
            ret = LLVMFuzzerTestOneInput_25(remainData, remainSize);
            break;
        case 26:
            ret = LLVMFuzzerTestOneInput_26(remainData, remainSize);
            break;
        case 27:
            ret = LLVMFuzzerTestOneInput_27(remainData, remainSize);
            break;
        case 28:
            ret = LLVMFuzzerTestOneInput_28(remainData, remainSize);
            break;
        case 29:
            ret = LLVMFuzzerTestOneInput_29(remainData, remainSize);
            break;
        case 30:
            ret = LLVMFuzzerTestOneInput_30(remainData, remainSize);
            break;
        case 31:
            ret = LLVMFuzzerTestOneInput_31(remainData, remainSize);
            break;
        case 32:
            ret = LLVMFuzzerTestOneInput_32(remainData, remainSize);
            break;
        case 33:
            ret = LLVMFuzzerTestOneInput_33(remainData, remainSize);
            break;
        case 34:
            ret = LLVMFuzzerTestOneInput_34(remainData, remainSize);
            break;
        case 35:
            ret = LLVMFuzzerTestOneInput_35(remainData, remainSize);
            break;
        case 36:
            ret = LLVMFuzzerTestOneInput_36(remainData, remainSize);
            break;
        default:
            return 0;
    }
    __AFL_LEAK_CHECK();
    return ret;
}
