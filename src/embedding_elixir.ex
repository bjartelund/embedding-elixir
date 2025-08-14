
defmodule Mnemosyne.Embedding do
  use GenServer
  @name __MODULE__
  @serving_name :mnemo_emb

  @moduledoc """
  Provides a GenServer to generate a normalized embedding for a given text using Bumblebee and Scholar.
  Uses a supervised Nx.Serving for batching and fast inference, and ensures EXLA is used as backend.
  Intended to be called from Gleam via Erlang FFI (Glixir).
  """

  # Public API to start the GenServer only
  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts, name: @name)
  end

  # Build the Nx.Serving with pinned shapes and EXLA config
  def build_serving() do
    Nx.Defn.default_options(compiler: EXLA, client: :host)
    {:ok, model} = Bumblebee.load_model({:hf, "sentence-transformers/all-MiniLM-L6-v2"})
    {:ok, tokenizer} = Bumblebee.load_tokenizer({:hf, "sentence-transformers/all-MiniLM-L6-v2"})
    Bumblebee.Text.TextEmbedding.text_embedding(model, tokenizer,
      output_pool: :mean_pooling,
      output_attribute: :hidden_state,
      compile: [batch_size: 8, sequence_length: 128],
      defn_options: [compiler: EXLA, client: :host]
    )
  end

  @impl true
  def init(_state), do: {:ok, %{}}

  @impl true
  def handle_call({"embed", text}, _from, state) when is_binary(text) do
    t0 = System.monotonic_time(:microsecond)
    try do
      result =
        Nx.Serving.batched_run(@serving_name, text)
        |> Map.fetch!(:embedding)
        |> Scholar.Preprocessing.normalize()
        |> Nx.to_flat_list()
      t1 = System.monotonic_time(:microsecond)
      IO.inspect((t1 - t0)/1_000, label: "serving_ms")
      {:reply, {:ok, result}, state}
    rescue
      e -> {:reply, {:error, Exception.message(e)}, state}
    end
  end

  def handle_call(_msg, _from, state), do: {:reply, {:error, :unknown_call}, state}
end
