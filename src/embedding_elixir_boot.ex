defmodule Mnemosyne.EmbeddingBoot do
  def start_supervisor do
    Mnemosyne.EmbeddingApp.start(:normal, [])
  end
end
