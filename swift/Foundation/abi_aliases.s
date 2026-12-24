// P27.3z+4: ABI name aliases.  Apple's Foundation declares NSData in the
// Foundation Clang module (mangles as __C.NSData / `So6NSDataC`); our NSData is
// a Swift class in the standalone Foundation module.  The Swift function below
// takes/returns the same object reference at the ABI level, so export the
// Apple-mangled name as an alias of our implementation.
.text
.globl _$s10Foundation4DataV19_bridgeToObjectiveCSo6NSDataCyF
_$s10Foundation4DataV19_bridgeToObjectiveCSo6NSDataCyF = _$s10Foundation4DataV19_bridgeToObjectiveCAA6NSDataCyF
