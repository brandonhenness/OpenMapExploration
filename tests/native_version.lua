-- Downloaded reference modules need an explicit version; installed sources use
-- their manifest so a smoke test cannot silently label a new release as an old one.
return function(source)
    local requested = os.getenv("OPENMAP_TEST_VERSION")
    if requested == "" then requested = nil end
    local file = io.open(source .. "/OpenMap.toc", "rb")
    local version
    if file then
        version = file:read("*a"):match("## Version:%s*([^\r\n]+)")
        file:close()
        assert(version, "Native OpenMap manifest has no version")
    end
    assert(not (requested and version and requested ~= version), "OPENMAP_TEST_VERSION differs from native manifest")
    return assert(version or requested, "Set OPENMAP_TEST_VERSION when native reference has no OpenMap.toc")
end
