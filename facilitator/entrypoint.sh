
find /usr/src/app/assets/exams -type d -path "*/*/scripts" | while read scripts_dir; do \
    exam_dir=$(dirname "$scripts_dir"); \
    cd "$exam_dir"; \
    echo "Creating tar archive of assets in $exam_dir"; \
    # Manifest-based exams additionally ship these declarative asset dirs; \
    # include them so the jumphost receives the full set. \
    dirs="scripts/"; \
    for extra in manifests taskfiles hooks; do \
        if [ -d "$extra" ]; then \
            dirs="$dirs $extra/"; \
        fi; \
    done; \
    tar -czf assets.tar.gz $dirs; \
    rm -rf scripts/; \
    cd - > /dev/null; \
done

echo "Assets created"

# Start the application
node src/app.js