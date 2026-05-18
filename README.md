# MossTTSNanoEx

Elixir adapter for [MOSS-TTS-Nano-100M](https://huggingface.co/OpenMOSS-Team/MOSS-TTS-Nano-100M) — tiny multilingual TTS with voice cloning.

- 0.1B parameters, CPU-friendly
- 20 languages (Chinese, English, Japanese, Korean, etc.)
- Voice cloning from short reference clips
- Continuation mode
- True streaming: get audio chunks as they are generated

## Installation

Add to your `mix.exs`:

```elixir
def deps do
  [
    {:moss_tts_nano_ex, "~> 0.1.0"}
  ]
end
```

Install Python dependencies:

```bash
pip install torch torchaudio transformers soundfile msgpack numpy
```

## Quick Start

```elixir
# Start the model server
{:ok, pid} = MossTTSNanoEx.start_link(device: "cpu")

# Wait for model to load (up to 3 minutes)
:ok = MossTTSNanoEx.await_ready(pid)

# List available voices
{:ok, voices} = MossTTSNanoEx.list_voices(pid)

# Generate speech with a built-in voice
{:ok, audio} =
  MossTTSNanoEx.generate(pid, "Hello, world!", voice: "Junhao")

# Save to WAV file
:ok = MossTTSNanoEx.save(audio, "output.wav")
```

## Voice Cloning

```elixir
{:ok, audio} =
  MossTTSNanoEx.generate(
    pid,
    "Hello in my voice!",
    mode: :voice_clone,
    prompt_audio_path: "reference.wav"
  )
```

## Continuation Mode

```elixir
{:ok, audio} =
  MossTTSNanoEx.generate(
    pid,
    " ...to be continued",
    mode: :continuation,
    prompt_audio_path: "reference.wav",
    prompt_text: "original transcript here"
  )
```

## Streaming

```elixir
{:ok, ref} =
  MossTTSNanoEx.generate_streaming_async(pid, "Long text here...")

# Poll for chunks
stream_loop(pid, ref)

defp stream_loop(pid, ref) do
  case MossTTSNanoEx.next_chunk(pid, ref) do
    {:ok, chunk} -> play_chunk(chunk); stream_loop(pid, ref)
    :eos -> :ok
    {:error, reason} -> Logger.error("Stream error: #{reason}")
  end
end
```

Or collect everything at once:

```elixir
{:ok, ref} =
  MossTTSNanoEx.generate_streaming_async(pid, "Long text...")

{:ok, full_audio} = MossTTSNanoEx.collect_stream(pid, ref)
MossTTSNanoEx.save(full_audio, "output.wav")
```

## API Reference

- `start_link(opts)` — Start the model server
  - `:checkpoint` — Model path/HF ID (default: `"OpenMOSS-Team/MOSS-TTS-Nano-100M"`)
  - `:device` — `"cpu"`, `"cuda"`, `"auto"` (default: `"cpu"`)
- `info(pid)` — Get runtime model information
- `await_ready(pid, timeout)` — Wait for model loading
- `list_voices(pid)` — List built-in voice presets
- `generate(pid, text, opts)` — Synchronous speech generation
- `generate_streaming_async(pid, text, opts)` — Start streaming
- `next_chunk(pid, ref)` — Get next chunk from stream
- `collect_stream(pid, ref)` — Collect all chunks from stream
- `save(audio, path)` — Save audio binary to WAV file
- `stop(pid)` — Gracefully stop the server

## Requirements

- Python ≥ 3.10 with torch, transformers, and the MOSS-TTS-Nano runtime
- CPU (4+ cores) or CUDA GPU (recommended)
- Elixir ≥ 1.14

## License

Apache-2.0
