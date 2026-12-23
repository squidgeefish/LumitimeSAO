# Lumitime SAO

Tamura Electric's Lumitime line of clocks is (in)famous for utilizing a seven-segment display output while actually running the whole mess off a single motor and a cleverly-designed set of cams that would engage the proper neon bulbs at the proper times. The Lumitime is less well-known for its mildly hypnotic seconds indicator, which consisted of a clever backlit interference pattern that was spun by the main drive motor.

![Lumitime SAO render](./lumitime-render.png)

This SAO is a standalone version of said seconds indicator. Originally I was going to have it be run by some tiny stepper motors from Aliexpress, but I managed to fry two of them in short order while testing and decided that, in the interest of time, it would be simpler to have the inner disc be run by hand instead.

If you attended Hackaday Supercon 10, you may have seen this hand-powered one. I am hoping to respin this design (pun intended) to include an actual motor drive for Supercon 11.

There are five 0805 LED footprints left unpopulated on the bottom of the board as an exercise for the reader; these act as a sort of "underglow" when the SAO is mounted on a badge.

## Ordering

The stackup I used for this was as follows:

| PCB        | Thickness | Comments |
|----------------|-------|----------|
| Lumitime Top   | 0.4mm | 0.6mm might be better but will diffuse more |
| Lumitime Inner | 0.6mm | Edge-plated for the avoidance of splinters, requires ENIG |
| Lumitime SAO   | 1.2mm | JLCPCB assembly on top side only |

The main SAO PCB was designed in a big hurry and as such is egregiously over-engineered: we have five constant-current multi-channel LED drivers running a total of 136 0402 LEDs on the top side of the board. This was my way to guarantee I'd have even illumination of the inner disc without actually having boards in-hand to verify...

This worked swimmingly (at the cost of an inflated BOM and a PCB that acts as a bit of a space heater); I only needed to have 20 of the 112 inner LEDs illuminated at moderate brightness in order to have perfectly uniform lighting thanks to FR4's natural diffusing properties.

If you want to build this over-engineered mess for yourself, I recommend increasing the values of the current shunt resistors `R1`, `R2`, `R3`, `R4`, `R5` - while 40mA is the maximum current for the cheap red LEDs used here, I wound up running my reduced subset of LEDs at 12/63 steps on the constant-current controllers (so nominally 8mA each). Stepping up to the 5k resistor recommended in the datasheet for 16mA per-channel current is probably a perfectly safe bet.

## Programming

Check out the `ch32fun` submodule and then use the associated Makefile to flash the CH32V003 controller. The firmware is currently an incredibly bare-bones implementation that turns on as many LEDs as necessary. I hope to revisit this soon to provide an entirely DMA-driven SPI/GPIO update loop that allows for much more interesting animation patterns.

Note that in order to drive the last four "hour" LED segments and the five optional "underglow" LEDs using `U6`, you'll need to reallocate `PD7` from being a reset pin to being a GPIO. You can do this using `minichlink -D`.
