# aoc_2026

Wanted to try out Gleam this year (continuing my tradition of trying new langs)

- 2022 - Rust. My beloved
- 2023 - Haskell. A great pure FP lang I learned in my job. Made me think differently and I write more functional Rust
  now
- 2024 - Zig. I thought it would be up my alley, but really didn't like it much.
  Part of that is probably due to AoC puzzle type problems being absolutely _not_ the target domain.
  It also seemed just like a PL regression compared to Rust and Haskell.
  Lots have changed since this time though so who knows, I might return to it.
- 2025 - `no_std` Rust. Only did one day of this, kind of a ridiculous concept lol but this is what I use professionally
  so wanted to give it a shot
- 2026 - Gleam (then Rust). I heard great things about the BEAM/OTP. And found Gleam in that ecosystem to have really
  nice features, so I tried it. I actually quite liked it! There are some things I missed from Rust, though. Ultimately,
  my goal this year was to practice the craft of writing code, much like when I break out the hand tools in woodworking.
  And learning a new language at the same time makes solving the more difficult days challenging, so I switched to Rust
  after day 5.

## Development

`nix develop` / `direnv allow`

Gleam days

```sh
gleam run
gleam test
```

Rust days

```fish
cargo run --bin daynn 
cargo test --bin daynn
```
