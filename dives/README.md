# Reference tests

Run in Docker, from the repository root:

```sh
docker build -t dciem-test .
docker run --rm dciem-test make test
```

All three tests compare numerical output against rows transcribed from
`docs/Digital computation of decompression profiles.pdf`, rather than treating
an output snapshot as authoritative:

- `Standard Dive - 200ft 10m/NLDIV.LST`: D6S standard dive, Appendix 3,
  printed page 21 (PDF page 28). The PDF only prints rows through 225 minutes,
  so the comparator permits later output but validates every printed row.
- `Impulse Dive - 200ft 30m/NLDIV.LST`: D6SA impulse dive, Appendix 4,
  printed page 22 (PDF page 29). All rows through termination at 93 minutes
  are checked.
- `USN Dive Table 150ft 30m/NLDIV.LST`: D6ST table analysis, Appendix 5,
  printed page 23 (PDF page 30). All rows are checked.

Printer headings, spacing, carriage control and the altitude overlay are
excluded. Altitude is derived from the same controlling pressure already
checked and does not add an independent integration constraint.
`compare_output.awk` validates row order, time, actual depth, controlling
compartment and all four safe-ascent depths. Numerical columns allow 0.01 in
the printed units for historical floating-point rounding; the controlling
compartment must match exactly.

## Damaged scan digits

No wildcard values are present in the references. Ambiguous or damaged glyphs
were resolved by high-resolution inspection, adjacent-row continuity and
independent recomputation with the transcribed algorithm. In particular:

- Appendix 3 at 14.00 minutes resolves to depth/compartment 1 value 20.38;
  damaged fourth-compartment values at 32, 165, 180 and 195 minutes resolve to
  -17.88, -13.82, -14.00 and -14.20.
- Appendix 5 at 40.00 minutes, compartment 2 resolves to 6.18; at 44.00 and
  48.00 minutes, compartment 1 resolves to 16.48 and 12.08; at 71.40 minutes,
  compartment 1 resolves to -1.95.

These inferred cells now form explicit regression expectations. They agree
with the implementation to the report's two printed decimal places, but are
not claimed to be direct unambiguous readings of the damaged glyphs.

## Reconstructed D6ST behavior

The report includes the D6S source listing, but not the D6ST source. D6ST is
therefore reconstructed from its prose description and Appendix 5 output.
The old implementation failed the Appendix 5 reference: it left the 20 ft
stop at 38.00 rather than 40.20 minutes and followed a model-controlled ascent
instead of continuing at surface pressure after the table stops.

Stop arrival is resolved on the historical integration grid: arrival at 20 ft
is 32.20 minutes, and arrival at 10 ft is 40.40 minutes. Stop durations are
added to those arrival times. After the last stop (64.40), Appendix 5 continues
at surface pressure, with output every two minutes relative to that time,
until 71.40. This is analysis of an imposed profile, not a recommendation to
surface with a positive ceiling.
