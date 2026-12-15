// ir-missing-return.cpp
#include "slang-ir-missing-return.h"

#include "core/slang-type-text-util.h"
#include "slang-compiler.h"
#include "slang-ir-insts.h"
#include "slang-ir.h"
#include "slang-rich-diagnostics.h"

namespace Slang
{

// Returns false if compilation target does not allow and errors out(i.e. during downstream
// compilation) on missing returns.
static bool doesTargetAllowMissingReturns(CodeGenTarget target)
{
    if (isKhronosTarget(target) || isWGPUTarget(target))
    {
        return false;
    }

    return true;
}

// Calls `f` on each `missingReturn` terminator in the code of `inst` and its descendants, so
// that functions nested in generics are visited too.
template<typename F>
static void forEachMissingReturn(IRInst* inst, const F& f)
{
    if (auto code = as<IRGlobalValueWithCode>(inst))
    {
        for (auto block : code->getBlocks())
        {
            if (auto missingReturn = as<IRMissingReturn>(block->getTerminator()))
            {
                f(missingReturn);
            }
        }
    }

    for (auto childInst : inst->getDecorationsAndChildren())
    {
        forEachMissingReturn(childInst, f);
    }
}

void checkForMissingReturnsAfterLowering(
    IRModule* module,
    DiagnosticSink* sink,
    bool isMissingReturnAnError,
    bool diagnoseWarnings)
{
    forEachMissingReturn(
        module->getModuleInst(),
        [&](IRMissingReturn* missingReturn)
        {
            // Lowering marks the terminators it emits for this module's functions. The marker is
            // stripped at the end of lowering, so a terminator cloned from an imported module has
            // none.
            bool isOwnedByThisModule =
                missingReturn->findDecoration<IRHighLevelDeclDecoration>() != nullptr;

            if (isMissingReturnAnError && isOwnedByThisModule)
            {
                sink->diagnose(Diagnostics::MissingReturnError{
                    .requiredBy = "Slang 202c or later",
                    .location = missingReturn->sourceLoc,
                });
            }
            else if (diagnoseWarnings)
            {
                sink->diagnose(Diagnostics::MissingReturn{.location = missingReturn->sourceLoc});
            }
        });
}

void checkForMissingReturns(IRModule* module, DiagnosticSink* sink, CodeGenTarget target)
{
    if (doesTargetAllowMissingReturns(target))
    {
        return;
    }

    StringBuilder requiredByBuilder;
    requiredByBuilder << "target '"
                      << TypeTextUtil::getCompileTargetName(SlangCompileTarget(target)) << "'";
    String requiredBy = requiredByBuilder.produceString();

    forEachMissingReturn(
        module->getModuleInst(),
        [&](IRMissingReturn* missingReturn)
        {
            sink->diagnose(Diagnostics::MissingReturnError{
                .requiredBy = requiredBy,
                .location = missingReturn->sourceLoc,
            });
        });
}

} // namespace Slang
