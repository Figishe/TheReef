import os

def get_versioned_dir(base_dir):
    if not os.path.exists(base_dir):
        return base_dir

    version = 2
    while True:
        new_dir = f"{base_dir}_v{version}"
        if not os.path.exists(new_dir):
            return new_dir
        version += 1

def get_versioned_file(path):
    if not os.path.exists(path):
        return path

    base, ext = os.path.splitext(path)
    version = 2

    while True:
        new_path = f"{base}_v{version}{ext}"
        if not os.path.exists(new_path):
            return new_path
        version += 1