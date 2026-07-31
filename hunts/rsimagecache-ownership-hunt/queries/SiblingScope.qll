import cpp

// NOTE: scope path prefix adapted to this DB's extraction root (graphic_2d-rooted,
// i.e. getRelativePath() yields "modules/render_service/..." NOT "foundation/graphic/graphic_2d/...").
// Profile SEMANTICS (graphic_2d stub/.cpp files, excl. test/tests/mock/fuzz) are unchanged.
predicate isSiblingDiscoveryScope(FunctionCall fc) {
  (
    fc.getLocation().getFile().getRelativePath().matches("%_stub.cpp")
    or fc.getLocation().getFile().getRelativePath().matches("%/%_stub.cpp")
  )
  and
  not fc.getLocation().getFile().getRelativePath().matches("%/test/%")
  and not fc.getLocation().getFile().getRelativePath().matches("%/tests/%")
  and not fc.getLocation().getFile().getRelativePath().matches("%/mock/%")
  and not fc.getLocation().getFile().getRelativePath().matches("%/fuzz/%")
}

predicate isSiblingDiscoveryChallengeScope(FunctionCall fc) {
  (
    fc.getLocation().getFile().getRelativePath().matches("%.cpp")
    or fc.getLocation().getFile().getRelativePath().matches("%/%.cpp")
  )
  and
  not fc.getLocation().getFile().getRelativePath().matches("%/test/%")
  and not fc.getLocation().getFile().getRelativePath().matches("%/tests/%")
  and not fc.getLocation().getFile().getRelativePath().matches("%/mock/%")
  and not fc.getLocation().getFile().getRelativePath().matches("%/fuzz/%")
}
