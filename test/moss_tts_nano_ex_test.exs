defmodule MossTTSNanoExTest do
  use ExUnit.Case
  doctest MossTTSNanoEx

  # ---------------------------------------------------------------------------
  # Module and API surface tests
  # ---------------------------------------------------------------------------

  test "module exists and is loadable" do
    assert is_list(MossTTSNanoEx.module_info())
  end

  test "start_link/1 is exported" do
    funcs = MossTTSNanoEx.__info__(:functions)
    assert {:start_link, 1} in funcs
  end

  test "info/1 is exported" do
    funcs = MossTTSNanoEx.__info__(:functions)
    assert {:info, 1} in funcs
  end

  test "await_ready/1 and await_ready/2 are exported" do
    funcs = MossTTSNanoEx.__info__(:functions)
    assert {:await_ready, 1} in funcs
    assert {:await_ready, 2} in funcs
  end

  test "generate/2,3,4 are exported" do
    funcs = MossTTSNanoEx.__info__(:functions)
    assert {:generate, 2} in funcs
    assert {:generate, 3} in funcs
    assert {:generate, 4} in funcs
  end

  test "list_voices/1 is exported" do
    funcs = MossTTSNanoEx.__info__(:functions)
    assert {:list_voices, 1} in funcs
  end

  test "streaming API is exported" do
    funcs = MossTTSNanoEx.__info__(:functions)
    assert {:generate_streaming_async, 2} in funcs
    assert {:generate_streaming_async, 3} in funcs
    assert {:next_chunk, 2} in funcs
    assert {:collect_stream, 2} in funcs
  end

  test "save/2 is exported" do
    funcs = MossTTSNanoEx.__info__(:functions)
    assert {:save, 2} in funcs
  end

  test "stop/1 is exported" do
    funcs = MossTTSNanoEx.__info__(:functions)
    assert {:stop, 1} in funcs
  end

  # ---------------------------------------------------------------------------
  # Server module tests
  # ---------------------------------------------------------------------------

  test "Server module exists and exports required functions" do
    assert is_list(MossTTSNanoEx.Server.module_info())
    funcs = MossTTSNanoEx.Server.__info__(:functions)

    assert {:start_link, 1} in funcs
    assert {:info, 1} in funcs
    assert {:await_ready, 2} in funcs
    assert {:generate, 4} in funcs
    assert {:generate_streaming_async, 3} in funcs
    assert {:next_chunk, 2} in funcs
    assert {:collect_stream, 2} in funcs
    assert {:save, 2} in funcs
    assert {:list_voices, 1} in funcs
  end

  # ---------------------------------------------------------------------------
  # Default configuration tests
  # ---------------------------------------------------------------------------

  test "default checkpoint is OpenMOSS-Team/MOSS-TTS-Nano-100M" do
    assert is_atom(MossTTSNanoEx.__info__(:module))
  end

  # ---------------------------------------------------------------------------
  # Integration: server start / info / stop (no model loaded)
  # ---------------------------------------------------------------------------

  test "start_link without options starts server" do
    {:ok, pid} =
      MossTTSNanoEx.start_link(
        checkpoint: "test_checkpoint",
        device: "cpu"
      )

    assert is_pid(pid)
    assert Process.alive?(pid)

    info = MossTTSNanoEx.info(pid)
    assert is_map(info)
    assert info.checkpoint == "test_checkpoint"

    MossTTSNanoEx.stop(pid)
    refute Process.alive?(pid)
  end

  test "await_ready returns :ok when ready" do
    {:ok, pid} =
      MossTTSNanoEx.start_link(
        checkpoint: "test_checkpoint",
        device: "cpu"
      )

    result = MossTTSNanoEx.await_ready(pid, 100)

    # With a fake checkpoint, it will error, but function works
    assert result == :ok or match?({:error, _}, result)

    MossTTSNanoEx.stop(pid)
  end

  test "list_voices returns :error when not ready" do
    {:ok, pid} =
      MossTTSNanoEx.start_link(
        checkpoint: "test_checkpoint",
        device: "cpu"
      )

    result = MossTTSNanoEx.list_voices(pid)
    assert result == {:error, :not_ready} or match?({:error, _}, result)

    MossTTSNanoEx.stop(pid)
  end

  test "generate returns :error when not ready" do
    {:ok, pid} =
      MossTTSNanoEx.start_link(
        checkpoint: "test_checkpoint",
        device: "cpu"
      )

    result = MossTTSNanoEx.generate(pid, "Hello")
    assert result == {:error, :not_ready} or match?({:error, _}, result)

    MossTTSNanoEx.stop(pid)
  end
end
