#ifndef DARWULATOR_NSDECIMAL_H
#define DARWULATOR_NSDECIMAL_H
/* Apple-ABI `Decimal` (C `NSDecimal`, imported with Swift name `Decimal`). */
typedef struct __attribute__((swift_name("Decimal"))) {
    signed int _exponent:8;
    unsigned int _length:4;
    unsigned int _isNegative:1;
    unsigned int _isCompact:1;
    unsigned int _reserved:18;
    unsigned short _mantissa[8];
} NSDecimal;
#endif
