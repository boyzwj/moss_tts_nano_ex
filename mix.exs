defmodule MossTTSNanoEx.MixProject do
  use Mix.Project

  @version "0.1.0"
  @source_url "https://github.com/boyzwj/moss_tts_nano_ex"

  def project do
    [
      app: :moss_tts_nano_ex,
      version: @version,
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description: description(),
      package: package(),
      source_url: @source_url,
      docs: docs()
    ]
  end

  def application do
    [
      extra_applications: [:logger],
      mod: {MossTTSNanoEx.Application, []}
    ]
  end

  defp deps do
    [
      {:msgpax, "~> 2.4"},
      {:telemetry, "~> 1.2"},
      {:ex_doc, ">= 0.0.0", only: :dev, runtime: false}
    ]
  end

  defp description do
    """
    Elixir adapter for MOSS-TTS-Nano-100M — tiny multilingual TTS with voice cloning.

    - 0.1B parameters, CPU-friendly
    - 20 languages (Chinese, English, Japanese, Korean, etc.)
    - Voice cloning from short reference clips
    - Continuation mode
    - True streaming: get audio chunks as they are generated
    - MessagePack binary-framing protocol via Erlang Port (zero-overhead audio transfer)
    """
  end

  defp package do
    [
      name: "moss_tts_nano_ex",
      licenses: ["Apache-2.0"],
      links: %{
        "GitHub" => @source_url,
        "Model" => "https://huggingface.co/OpenMOSS-Team/MOSS-TTS-Nano-100M",
        "Tokenizer" => "https://huggingface.co/OpenMOSS-Team/MOSS-Audio-Tokenizer-Nano"
      },
      files: ~w(lib priv README.md mix.exs LICENSE .formatter.exs)
    ]
  end

  defp docs do
    [
      main: "MossTTSNanoEx",
      source_ref: "v#{@version}",
      source_url: @source_url,
      groups_for_modules: [
        "MossTTSNanoEx": [MossTTSNanoEx, MossTTSNanoEx.Server]
      ]
    ]
  end
end
