import gleam/dynamic
import gleam/dynamic/decode
import gleam/io
import gleam/string
import glixir

pub fn main() {
  let assert Ok(server) =
    glixir.start_genserver("Mnemosyne.Embedding", dynamic.int(0))
  let request =
    dynamic.array([
      dynamic.string("embed"),
      dynamic.string("Software engineer in the Healthcare industry"),
    ])
  io.println("Request: " <> string.inspect(request))
  // Timeout is not configurable in this version of glixir, using default
  let reply =
    glixir.call_genserver_timeout(server, request, 180_000, decode.dynamic)
  io.println("Raw reply: " <> string.inspect(reply))
}
