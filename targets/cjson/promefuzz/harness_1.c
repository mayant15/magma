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

    switch (driverIndex % 37) {
        case 0:
            return LLVMFuzzerTestOneInput_0(remainData, remainSize);
        case 1:
            return LLVMFuzzerTestOneInput_1(remainData, remainSize);
        case 2:
            return LLVMFuzzerTestOneInput_2(remainData, remainSize);
        case 3:
            return LLVMFuzzerTestOneInput_3(remainData, remainSize);
        case 4:
            return LLVMFuzzerTestOneInput_4(remainData, remainSize);
        case 5:
            return LLVMFuzzerTestOneInput_5(remainData, remainSize);
        case 6:
            return LLVMFuzzerTestOneInput_6(remainData, remainSize);
        case 7:
            return LLVMFuzzerTestOneInput_7(remainData, remainSize);
        case 8:
            return LLVMFuzzerTestOneInput_8(remainData, remainSize);
        case 9:
            return LLVMFuzzerTestOneInput_9(remainData, remainSize);
        case 10:
            return LLVMFuzzerTestOneInput_10(remainData, remainSize);
        case 11:
            return LLVMFuzzerTestOneInput_11(remainData, remainSize);
        case 12:
            return LLVMFuzzerTestOneInput_12(remainData, remainSize);
        case 13:
            return LLVMFuzzerTestOneInput_13(remainData, remainSize);
        case 14:
            return LLVMFuzzerTestOneInput_14(remainData, remainSize);
        case 15:
            return LLVMFuzzerTestOneInput_15(remainData, remainSize);
        case 16:
            return LLVMFuzzerTestOneInput_16(remainData, remainSize);
        case 17:
            return LLVMFuzzerTestOneInput_17(remainData, remainSize);
        case 18:
            return LLVMFuzzerTestOneInput_18(remainData, remainSize);
        case 19:
            return LLVMFuzzerTestOneInput_19(remainData, remainSize);
        case 20:
            return LLVMFuzzerTestOneInput_20(remainData, remainSize);
        case 21:
            return LLVMFuzzerTestOneInput_21(remainData, remainSize);
        case 22:
            return LLVMFuzzerTestOneInput_22(remainData, remainSize);
        case 23:
            return LLVMFuzzerTestOneInput_23(remainData, remainSize);
        case 24:
            return LLVMFuzzerTestOneInput_24(remainData, remainSize);
        case 25:
            return LLVMFuzzerTestOneInput_25(remainData, remainSize);
        case 26:
            return LLVMFuzzerTestOneInput_26(remainData, remainSize);
        case 27:
            return LLVMFuzzerTestOneInput_27(remainData, remainSize);
        case 28:
            return LLVMFuzzerTestOneInput_28(remainData, remainSize);
        case 29:
            return LLVMFuzzerTestOneInput_29(remainData, remainSize);
        case 30:
            return LLVMFuzzerTestOneInput_30(remainData, remainSize);
        case 31:
            return LLVMFuzzerTestOneInput_31(remainData, remainSize);
        case 32:
            return LLVMFuzzerTestOneInput_32(remainData, remainSize);
        case 33:
            return LLVMFuzzerTestOneInput_33(remainData, remainSize);
        case 34:
            return LLVMFuzzerTestOneInput_34(remainData, remainSize);
        case 35:
            return LLVMFuzzerTestOneInput_35(remainData, remainSize);
        case 36:
            return LLVMFuzzerTestOneInput_36(remainData, remainSize);
        default:
            return 0;
    }
}
