defmodule Mnemosyne.EmbeddingApp do
  use Application

  def start(_type, _args) do
    children = [
      {Nx.Serving,
        name: :mnemo_emb,
        serving: Mnemosyne.Embedding.build_serving(),
        batch_size: 8,
        batch_timeout: 5,
        
      },
      {Mnemosyne.Embedding, []}
    ]

    opts = [strategy: :one_for_one, name: Mnemosyne.EmbeddingApp.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
