
# embedding_elixir

**embedding_elixir** provides a bridge between Gleam and Elixir for generating text embeddings. It uses an Elixir GenServer (`Mnemosyne.Embedding`) that loads a sentence transformer model via Bumblebee and Scholar, and exposes a function to generate normalized vector embeddings for input text. Gleam code communicates with this GenServer using the Glixir FFI, making it easy to request embeddings from Gleam code and receive the results.

**Key features:**
- Elixir GenServer loads and serves a HuggingFace sentence transformer model.
- Embedding requests are made from Gleam using Glixir.
- Embeddings are normalized and returned as flat lists.
- Useful for projects needing semantic text representations in Gleam/Elixir environments.

[![Package Version](https://img.shields.io/hexpm/v/embedding_elixir)](https://hex.pm/packages/embedding_elixir)
[![Hex Docs](https://img.shields.io/badge/hex-docs-ffaff3)](https://hexdocs.pm/embedding_elixir/)

```sh
gleam add embedding_elixir@1
```
```gleam
import embedding_elixir

pub fn main() -> Nil {
  // TODO: An example of the project in use
}
```

Further documentation can be found at <https://hexdocs.pm/embedding_elixir>.

## Development

```sh
gleam run   # Run the project
gleam test  # Run the tests
```
