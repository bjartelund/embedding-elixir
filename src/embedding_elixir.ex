defmodule Mnemosyne.Embedding do

  use GenServer
  @name __MODULE__

  alias Bumblebee.Text.TextEmbedding
  require Nx
  alias Scholar.Preprocessing

  @moduledoc """
  Provides a GenServer to generate a normalized embedding for a given text using Bumblebee and Scholar.
  Intended to be called from Gleam via Erlang FFI (Glixir).
  """

  @model {:hf, "sentence-transformers/all-MiniLM-L6-v2"}

  # GenServer API
  def start_link(opts) do
    GenServer.start_link(__MODULE__,opts,name: @name)
  end

  @impl true
  def init(_state) do
    # Load model and tokenizer once at startup
    case {Bumblebee.load_model(@model), Bumblebee.load_tokenizer(@model)} do
      {{:ok, model_info}, {:ok, tokenizer}} ->
        serving = TextEmbedding.text_embedding(model_info, tokenizer,
          output_pool: :mean_pooling,
          output_attribute: :hidden_state
        )
        {:ok, %{serving: serving}}
      {error, _} ->
        {:stop, {:model_load_error, error}}
      {_, error} ->
        {:stop, {:tokenizer_load_error, error}}
    end
  end

  @impl true


  def handle_call({"embed", text}, _from, %{serving: serving} = state) when is_binary(text) do
    IO.inspect({"embed", text}, label: "handle_call matched: embed")
    case embed(serving, text) do
      {:ok, embedding} -> {:reply, embedding, state}
      {:error, reason} -> {:reply, {:error, reason}, state}
    end
  end

  def handle_call(msg, _from, state) do
    IO.inspect(msg, label: "handle_call unmatched")
    {:reply, {:error, :unknown_call}, state}
  end

  def handle_call(_msg, _from, state) do
    {:reply, {:error, :unknown_call}, state}
  end

  # Embedding logic
  @doc """
  Returns a normalized embedding for the given text.
  """
  # @spec removed: embed/2 is now used internally only
  def embed(serving, text) when is_binary(text) do
    try do
      result =
        Nx.Serving.run(serving, text)[:embedding]
        |> Preprocessing.normalize()
      {:ok, Nx.to_flat_list(result)}
    rescue
      e -> {:error, Exception.message(e)}
    end
  end
end
