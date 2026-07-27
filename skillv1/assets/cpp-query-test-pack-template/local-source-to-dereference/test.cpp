extern const void *__TEST_SOURCE_FUNCTION__();

int bad_direct()
{
    return *reinterpret_cast<const int *>(__TEST_SOURCE_FUNCTION__());
}

int bad_initializer()
{
    const void *bytes = __TEST_SOURCE_FUNCTION__();
    return *reinterpret_cast<const int *>(bytes);
}

int bad_two_hops()
{
    const void *first = __TEST_SOURCE_FUNCTION__();
    const void *second = first;
    return *reinterpret_cast<const int *>(second);
}

int safe_unrelated()
{
    static const int trusted = 7;
    const void *untrusted = __TEST_SOURCE_FUNCTION__();
    (void)untrusted;
    return *reinterpret_cast<const int *>(&trusted);
}
