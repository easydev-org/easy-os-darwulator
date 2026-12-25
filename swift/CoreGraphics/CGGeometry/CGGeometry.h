#ifndef DW_COREGRAPHICS_CGGEOMETRY_H
#define DW_COREGRAPHICS_CGGEOMETRY_H
#include <stdint.h>

/* Clang-side declarations of the CoreGraphics geometry types. The Swift
 * CoreGraphics overlay (CoreGraphics.swift) re-exports this module and adds
 * the Swift API/conformances, mirroring Apple's Clang + overlay layout so the
 * mangled names match (So7CGPointV, So6CGRectV, So9CGLineCapV, ...). */
typedef double CGFloat;
typedef struct CGPoint { CGFloat x; CGFloat y; } CGPoint;
typedef struct CGSize { CGFloat width; CGFloat height; } CGSize;
typedef struct CGVector { CGFloat dx; CGFloat dy; } CGVector;
typedef struct CGRect { CGPoint origin; CGSize size; } CGRect;
typedef struct CGAffineTransform { CGFloat a, b, c, d; CGFloat tx, ty; } CGAffineTransform;
typedef enum __attribute__((enum_extensibility(open))) CGLineCap : int32_t {
    kCGLineCapButt, kCGLineCapRound, kCGLineCapSquare
} CGLineCap;
typedef enum __attribute__((enum_extensibility(open))) CGLineJoin : int32_t {
    kCGLineJoinMiter, kCGLineJoinRound, kCGLineJoinBevel
} CGLineJoin;
typedef enum __attribute__((enum_extensibility(open))) CGPathDrawingMode : int32_t {
    kCGPathFill, kCGPathEOFill, kCGPathStroke, kCGPathFillStroke, kCGPathEOFillStroke
} CGPathDrawingMode;
typedef enum __attribute__((enum_extensibility(open))) CGBlendMode : int32_t {
    kCGBlendModeNormal, kCGBlendModeMultiply, kCGBlendModeScreen, kCGBlendModeOverlay,
    kCGBlendModeDarken, kCGBlendModeLighten, kCGBlendModeColorDodge, kCGBlendModeColorBurn,
    kCGBlendModeSoftLight, kCGBlendModeHardLight, kCGBlendModeDifference, kCGBlendModeExclusion,
    kCGBlendModeHue, kCGBlendModeSaturation, kCGBlendModeColor, kCGBlendModeLuminosity,
    kCGBlendModeClear, kCGBlendModeCopy, kCGBlendModeSourceIn, kCGBlendModeSourceOut,
    kCGBlendModeSourceAtop, kCGBlendModeDestinationOver, kCGBlendModeDestinationIn,
    kCGBlendModeDestinationOut, kCGBlendModeDestinationAtop, kCGBlendModeXOR,
    kCGBlendModePlusDarker, kCGBlendModePlusLighter
} CGBlendMode;

#endif
