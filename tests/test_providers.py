import mirrorcore


def test_mirrorcore_fallback_and_lint():
    """When Anthropic is not configured, `generate_mirrorback` should return
    a deterministic fallback that starts with 'OBSERVATION:' and lint should
    detect forbidden language like 'should'."""

    text = mirrorcore.generate_mirrorback("I feel unsure about this path.", context={})
    assert text.startswith("OBSERVATION:")

    lint_ok = mirrorcore.mirrorcore_lint("You should try to do X")
    assert lint_ok["passed"] is False
    assert any("should" in p for p in lint_ok["violations"]) or len(lint_ok["violations"]) > 0
