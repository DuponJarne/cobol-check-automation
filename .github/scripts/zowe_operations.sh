#!/bin/bash
set -e

# zowe_operations.sh
# Sets up USS directory on the mainframe and uploads COBOL Check + JCL files.

UPPERCASE_USERNAME=$(echo "$ZOWE_USERNAME" | tr '[:lower:]' '[:upper:]')
LOWERCASE_USERNAME=$(echo "$ZOWE_USERNAME" | tr '[:upper:]' '[:lower:]')
USS_DIR="/z/$LOWERCASE_USERNAME/cobolcheck"

# Check if directory exists, create if it doesn't
if ! zowe zos-files list uss-files "$USS_DIR" &>/dev/null; then
  echo "Directory $USS_DIR does not exist. Creating it..."
  zowe zos-files create uss-directory "$USS_DIR"
else
  echo "Directory $USS_DIR already exists."
fi

# Upload cobol-check directory (keeping jar binary)
echo "Uploading ./cobol-check to $USS_DIR..."
zowe zos-files upload dir-to-uss "./cobol-check" "$USS_DIR" --recursive --binary-files "cobol-check-0.2.19.jar"

# Upload mainframe_operations.sh to USS
echo "Uploading mainframe_operations.sh to $USS_DIR..."
zowe zos-files upload file-to-uss ".github/scripts/mainframe_operations.sh" "$USS_DIR/mainframe_operations.sh"

# Upload JCL files directly to MVS dataset
for program in NUMBERS EMPPAY DEPTPAY; do
  if [ -f "${program}.JCL" ]; then
    echo "Uploading ${program}.JCL to ${UPPERCASE_USERNAME}.JCL(${program})..."
    zowe zos-files upload file-to-data-set "${program}.JCL" "${UPPERCASE_USERNAME}.JCL(${program})"
  else
    echo "Warning: ${program}.JCL not found"
  fi
done

# Verify upload
echo "Verifying USS upload:"
zowe zos-files list uss-files "$USS_DIR"
