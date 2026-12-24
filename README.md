# 🌡️ Temperature Converter in 8086 Assembly

![Language](https://img.shields.io/badge/language-8086%20Assembly-1c4e74)
![Emulator](https://img.shields.io/badge/emulator-EMU8086-c97a00)
![Course](https://img.shields.io/badge/course-COAL-2e7d32)

**[Conversions](#conversions) · [Run it](#how-to-run) · [Quiz](#guess-the-output) · [How it works](#how-it-works) · [Limitations](#limitations)**

A menu-driven converter between Celsius, Fahrenheit and Kelvin, written in 8086 assembly and run in EMU8086. It accepts negative temperatures and returns to the menu after each result until you choose Exit.

![Converting -28 °C to Fahrenheit](images/output-negative.png)

## Conversions

| Option | Conversion | Formula |
|---|---|---|
| 1 | Celsius to Fahrenheit | `F = C * 9 / 5 + 32` |
| 2 | Fahrenheit to Celsius | `C = (F - 32) * 5 / 9` |
| 3 | Celsius to Kelvin | `K = C + 273` |
| 4 | Kelvin to Celsius | `C = K - 273` |
| 5 | Exit | |

## How to run

1. Open `Temperature_Converter.asm` in EMU8086.
2. Click **Emulate**, then **Run**.
3. Press a menu key from 1 to 5, type a whole number, and press Enter.

## Guess the output

Work out the answer, then click to check it.

<details>
<summary>🔥 Option 1, input <code>100</code></summary>

**212**: the boiling point of water in Fahrenheit.
</details>

<details>
<summary>🥶 Option 1, input <code>-40</code></summary>

**-40**: the one temperature where Celsius and Fahrenheit match.
</details>

<details>
<summary>🤔 Option 1, input <code>37</code></summary>

**98**, not 98.6: integer division drops the decimal part.
</details>

<details>
<summary>🧊 Option 2, input <code>0</code></summary>

**-17**: the exact answer is -17.78, and the decimal part is dropped.
</details>

<details>
<summary>🌌 Option 3, input <code>-273</code></summary>

**0**: absolute zero, using 273 as the offset.
</details>

## How it works

DOS only handles characters, so the program does its own number conversion. `READ_NUM` turns typed ASCII digits into a binary number, and `PRINT_NUM` turns the answer back into digits.

| Procedure | Purpose |
|---|---|
| `MAIN` | Shows the menu, reads the choice and applies the formula |
| `READ_NUM` | Reads digits until Enter and returns a signed number in `AX` |
| `PRINT_NUM` | Divides by 10 repeatedly and uses the stack to print the digits in order |
| `PRINT_STR` | Prints a `$`-terminated string |
| `CLEAR_SCREEN` | Clears the screen by setting 80x25 text mode |

Keyboard and text use DOS `INT 21h`. Clearing the screen uses BIOS `INT 10h`.

![Block diagram](images/block-diagram.png)

<details>
<summary>🗺️ Click to see the full flowchart</summary>

![Program flowchart](images/flowchart.png)

</details>

## Limitations

- Whole numbers only. Integer division drops the decimal part, so 37 °C shows as 98 °F instead of 98.6 °F.
- The intended input range is -999 to 999.
- Non-digit keys are not rejected while typing a number, and Backspace is not supported.
- A minus sign is accepted at any position, so `4-0` is read as -40.
- Temperatures below absolute zero are not rejected.
- Kelvin uses 273 instead of 273.15.

## Possible improvements

- Validate the input and reject values below absolute zero
- Show one decimal place by working in tenths of a degree
- Print the unit after each result
- Read live values from a sensor such as the LM35 in Proteus

## About

Final project for Computer Organization & Assembly Language (COAL) at Shaheed Zulfikar Ali Bhutto Institute of Science & Technology (SZABIST), submitted to Sir Muhammad Ishfaq in December 2026.
