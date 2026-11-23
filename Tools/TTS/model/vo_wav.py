"""Read and write TheReef's optional UTF-8 metadata in a RIFF/WAVE chunk."""

import hashlib
import json
import os
from pathlib import Path
import struct
import tempfile


CHUNK_ID = b"trvo"


def atomic_write(path: Path, data: bytes, *, replace: bool = True) -> None:
    stream = tempfile.NamedTemporaryFile(dir=path.parent, delete=False)
    temporary = Path(stream.name)
    try:
        with stream:
            stream.write(data)
            stream.flush()
            os.fsync(stream.fileno())
        if replace:
            os.replace(temporary, path)
        elif os.name == "nt":
            os.rename(temporary, path)
        else:
            os.link(temporary, path)
    finally:
        temporary.unlink(missing_ok=True)


def chunks(data: bytes):
    if data[:4] != b"RIFF" or data[8:12] != b"WAVE" or len(data) < 12:
        raise ValueError("Expected a RIFF/WAVE file")
    end = struct.unpack_from("<I", data, 4)[0] + 8
    if end != len(data):
        raise ValueError("Invalid RIFF size")
    position = 12
    while position < end:
        if position + 8 > end:
            raise ValueError("Incomplete WAV chunk header")
        kind, size = struct.unpack_from("<4sI", data, position)
        start = position + 8
        next_position = start + size + size % 2
        if start + size > end or next_position > end + 1:
            raise ValueError("Incomplete WAV chunk")
        yield kind, data[start:start + size], data[position:next_position]
        position = next_position


def inspect_wav(data: bytes) -> tuple[float, str, dict]:
    audio_hash = hashlib.sha256()
    byte_rate = 0
    audio_size = None
    metadata = {}
    for kind, payload, _ in chunks(data):
        if kind in (b"fmt ", b"data"):
            audio_hash.update(struct.pack("<4sI", kind, len(payload)))
            audio_hash.update(payload)
        if kind == b"fmt " and len(payload) >= 16:
            byte_rate = struct.unpack_from("<I", payload, 8)[0]
        elif kind == b"data":
            audio_size = len(payload)
        elif kind == CHUNK_ID:
            metadata = json.loads(payload)
            if not isinstance(metadata, dict) or metadata.get("version") != 1:
                raise ValueError("Unsupported VO metadata")
    if not byte_rate or audio_size is None:
        raise ValueError("Missing WAV format or audio")
    return audio_size / byte_rate, audio_hash.hexdigest(), metadata


def with_metadata(data: bytes, metadata: dict) -> bytes:
    body = bytearray(b"WAVE")
    for kind, payload, chunk in chunks(data):
        if kind != CHUNK_ID:
            body.extend(chunk)
            if len(payload) % 2 and len(chunk) == len(payload) + 8:
                body.append(0)
    payload = json.dumps({**metadata, "version": 1}, ensure_ascii=False).encode("utf-8")
    body.extend(struct.pack("<4sI", CHUNK_ID, len(payload)))
    body.extend(payload)
    if len(payload) % 2:
        body.append(0)
    return b"RIFF" + struct.pack("<I", len(body)) + body
