from pathlib import Path
import re
from struct import Struct


_MESH_SECTION = re.compile(
    rb"^[ \t]*\[MeshAndBsp [^\r\n\]]+\][ \t]*\r?\n", re.MULTILINE
)
_MESH_HEADER = Struct("<II")
_SECTION_END = re.compile(rb"[ \t]*\[\][ \t]*(?:\r?\n|\Z)")


def read_zen_text(path: Path) -> str:
    """Read the text of an ASCII ZEN, omitting its optional binary mesh and BSP."""
    data = path.read_bytes()
    mesh = _MESH_SECTION.search(data)
    if mesh is not None:
        if len(data) - mesh.end() < _MESH_HEADER.size:
            raise ValueError(f"{path}: truncated MeshAndBsp header")
        # The binary header stores the BSP version and the number of payload bytes.
        _, size = _MESH_HEADER.unpack_from(data, mesh.end())
        payload_end = mesh.end() + _MESH_HEADER.size + size
        if _SECTION_END.match(data, payload_end) is None:
            raise ValueError(f"{path}: invalid MeshAndBsp size or missing closing marker")
        data = data[:mesh.end()] + data[payload_end:]
    return data.decode("cp1251")
