import os


def get_versioned_file(path):
    base, ext = os.path.splitext(path)
    directory = os.path.dirname(path) or "."
    base_name = os.path.basename(base)
    version_prefix = os.path.normcase(f"{base_name}_v")
    max_version = 1 if os.path.exists(path) else 0

    if os.path.isdir(directory):
        for filename in os.listdir(directory):
            candidate_base, candidate_ext = os.path.splitext(os.path.normcase(filename))
            if candidate_ext != os.path.normcase(ext) or not candidate_base.startswith(version_prefix):
                continue

            suffix = candidate_base[len(version_prefix):]
            if suffix.isdigit():
                max_version = max(max_version, int(suffix))

    if max_version == 0:
        return path

    return f"{base}_v{max_version + 1}{ext}"
