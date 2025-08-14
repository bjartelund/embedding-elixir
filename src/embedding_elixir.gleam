import embedding_elixir_boot
import gleam/dynamic
import gleam/dynamic/decode
import gleam/io
import gleam/string
import glixir

pub fn main() {
  embedding_elixir_boot.start_supervisor()

  let assert Ok(server) =
    glixir.start_genserver("Mnemosyne.Embedding", dynamic.int(0))
  let request =
    dynamic.array([
      dynamic.string("embed"),
      dynamic.string("Software engineer in the Healthcare industry"),
    ])
  io.println("Request: " <> string.inspect(request))
  io.println("")

  let _ =
    glixir.call_genserver_timeout(server, request, 180_000, decode.dynamic)

  let _ =
    glixir.call_genserver_timeout(server, request, 180_000, decode.dynamic)

  let _ =
    glixir.call_genserver_timeout(server, request, 180_000, decode.dynamic)
}
