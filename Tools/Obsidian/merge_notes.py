import os

def merge_md_files(root_dir, output_file):
    with open(output_file, 'w', encoding='utf-8') as outfile:
        for dirpath, dirnames, filenames in os.walk(root_dir):
            for filename in filenames:
                if filename.lower().endswith('.md'):
                    full_path = os.path.join(dirpath, filename)
                    rel_path = os.path.relpath(full_path, root_dir)

                    outfile.write(f"\n\n---\n## Note file: {rel_path}\n---\n\n")

                    with open(full_path, 'r', encoding='utf-8') as infile:
                        content = infile.read()
                        outfile.write(content)

    print(f"Ready: {output_file}")


if __name__ == "__main__":
    root_directory = r"H:\My Drive\Gothic\The Reef (github)\Story"
    output_path = r"./Story.md"

    merge_md_files(root_directory, output_path)