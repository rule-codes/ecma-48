#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ECMA_48
    import Testing

    extension Allocations {

        @Test
        func `reading makes one allocation, for the array of runs its result holds`() {
            let text = "a"
            Self.record("ECMA.48.SGR.Text.init(reading:)", expected: 1) {
                Benchmark.consume(ECMA.`48`.SGR.Text(reading: text))
            }
        }
    }
#endif
