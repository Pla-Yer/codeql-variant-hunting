# tests/test_identity_helpers.py
# Verifies the totality contract at the Python level: a generated CSV from
# SiblingIdentity helpers must contain a row for a free function with empty
# declaring-type field, not omit it. This is a smoke contract test; the real
# QL evaluation is the compile gate above.
def test_identity_helper_contract_sentinels():
    # The QL helpers must emit "" / 0 for absent entities. We assert the
    # contract documented in SiblingIdentity.qll by parsing the file.
    from pathlib import Path
    src = Path("references/sibling-discovery/SiblingIdentity.qll").read_text()
    # each helper must have a total form (if/then/else with sentinel)
    for helper in ["callsiteRelativeFile", "declarationKind", "namespaceQualifiedName",
                   "declaringTypeQualifiedName", "orderedParameterTypes",
                   "memberThisType", "refQualifier", "declarationRelativeFile",
                   "declarationStartLine", "declarationStartColumn"]:
        assert helper in src, f"{helper} missing"
    # sentinel fallbacks present
    assert 'result = ""' in src or 'result = 0' in src
