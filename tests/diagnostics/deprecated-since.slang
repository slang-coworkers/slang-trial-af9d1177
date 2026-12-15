// deprecated-since.slang

// Tests the [DeprecatedSince(version, message)] and [RemovedSince(version, message)]
// attributes, which mark a declaration as deprecated/removed starting from a specific
// Slang language version. Uses of such declarations produce a warning (deprecated) or an
// error (removed) when compiled with `-std` at or above that version. When both attributes
// apply, RemovedSince takes precedence.

// Legacy: none of the attributes apply, so no diagnostics are expected.
//TEST:SIMPLE(filecheck=CHECK_LEGACY):-std legacy
//CHECK_LEGACY: result code = 0
//CHECK_LEGACY-NEXT: standard error = {
//CHECK_LEGACY-NEXT: }

// Slang 2025: only the deprecation warnings apply.
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_2025):-std 2025 -DSTD_2025

// Slang 2026: removal errors take precedence over deprecation warnings.
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_2026):-std 2026 -DSTD_2026

[DeprecatedSince(2025, "This will be removed in Slang 2026. Please switch to newWaveGetActiveMask().")]
[RemovedSince(2026, "Use newWaveGetActiveMask(), instead.")]
int oldWaveGetActiveMask()
{
    return 1;
}

int newWaveGetActiveMask()
{
    return 2;
}

[DeprecatedSince(2025, "Use NewAlias instead.")]
typealias OldAlias = int;

[DeprecatedSince(2025, "Use NewStruct instead.")]
struct OldStruct
{
    int x;
}

[RemovedSince(2026, "OldEnum has been removed. Use NewEnum instead.")]
enum OldEnum
{
    [DeprecatedSince(2025, "Use NewEnum.NewB instead.")]
    OldA = 0,
}

enum NewEnum
{
    NewB = 1,
}

[DeprecatedSince(2025, "The float helper extension is deprecated.")]
[RemovedSince(2026, "The float helper extension has been removed.")]
extension float
{
    int oldHelperMethod()
    {
        return 3;
    }
}

int main()
{
    int r = 0;
    float f = 1.0f;

#if defined(STD_2025)

    // All the declarations above are visible here, but only the deprecation
    // warnings apply at the 2025 language version.
    r += newWaveGetActiveMask();

    OldAlias a = 0;
/*CHECK_2025:
    ^^^^^^^^ use of declaration deprecated since a language version
    ^^^^^^^^ OldAlias has been deprecated since 2025 (Use NewAlias instead.)
*/
    r += a;

    OldStruct s;
/*CHECK_2025:
    ^^^^^^^^^ use of declaration deprecated since a language version
    ^^^^^^^^^ OldStruct has been deprecated since 2025 (Use NewStruct instead.)
*/
    s.x = 1;
    r += s.x;

    r += oldWaveGetActiveMask();
/*CHECK_2025:
         ^^^^^^^^^^^^^^^^^^^^ use of declaration deprecated since a language version
         ^^^^^^^^^^^^^^^^^^^^ oldWaveGetActiveMask has been deprecated since 2025 (This will be removed in Slang 2026. Please switch to newWaveGetActiveMask().)
*/

    r += f.oldHelperMethod();
/*CHECK_2025:
           ^^^^^^^^^^^^^^^ use of declaration deprecated since a language version
           ^^^^^^^^^^^^^^^ float has been deprecated since 2025 (The float helper extension is deprecated.)
*/

    OldEnum e = OldEnum.OldA;
/*CHECK_2025:
                        ^^^^ use of declaration deprecated since a language version
                        ^^^^ OldA has been deprecated since 2025 (Use NewEnum.NewB instead.)
*/
    r += int(e);

#elif defined(STD_2026)

    // At the 2026 language version, the removals apply and their errors take
    // precedence over the deprecation warnings.
    r += newWaveGetActiveMask();

    OldAlias a = 0;
/*CHECK_2026:
    ^^^^^^^^ use of declaration deprecated since a language version
    ^^^^^^^^ OldAlias has been deprecated since 2025 (Use NewAlias instead.)
*/
    r += a;

    OldStruct s;
/*CHECK_2026:
    ^^^^^^^^^ use of declaration deprecated since a language version
    ^^^^^^^^^ OldStruct has been deprecated since 2025 (Use NewStruct instead.)
*/
    s.x = 1;
    r += s.x;

    r += oldWaveGetActiveMask();
/*CHECK_2026:
         ^^^^^^^^^^^^^^^^^^^^ use of declaration removed since a language version
         ^^^^^^^^^^^^^^^^^^^^ oldWaveGetActiveMask has been removed since 2026 (Use newWaveGetActiveMask(), instead.)
*/

    r += f.oldHelperMethod();
/*CHECK_2026:
           ^^^^^^^^^^^^^^^ use of declaration removed since a language version
           ^^^^^^^^^^^^^^^ float has been removed since 2026 (The float helper extension has been removed.)
*/

    OldEnum e = OldEnum.OldA;
/*CHECK_2026:
    ^^^^^^^ use of declaration removed since a language version
    ^^^^^^^ OldEnum has been removed since 2026 (OldEnum has been removed. Use NewEnum instead.)
                ^^^^^^^ use of declaration removed since a language version
                ^^^^^^^ OldEnum has been removed since 2026 (OldEnum has been removed. Use NewEnum instead.)
                        ^^^^ use of declaration deprecated since a language version
                        ^^^^ OldA has been deprecated since 2025 (Use NewEnum.NewB instead.)
*/
    r += int(e);

#else

    // Legacy: everything is usable without any diagnostics.
    r += newWaveGetActiveMask();

    OldAlias a = 0;
    r += a;

    OldStruct s;
    s.x = 1;
    r += s.x;

    r += oldWaveGetActiveMask();

    r += f.oldHelperMethod();

    OldEnum e = OldEnum.OldA;
    r += int(e);

#endif

    return r;
}
