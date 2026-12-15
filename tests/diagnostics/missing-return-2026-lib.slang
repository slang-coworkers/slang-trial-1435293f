#language slang 2026

module "missing-return-2026-lib";

// Imported by missing-return-202c-import-2026.slang.
public int legacyMissingReturn(int x)
{
    if (x > 0)
        return 1;
}

[__unsafeForceInlineEarly]
public int legacyInlinedMissingReturn(int x)
{
    if (x > 0)
        return 1;
}
