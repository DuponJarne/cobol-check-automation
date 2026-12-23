#!/bin/sh

# mainframe_operations.sh
# Runs on z/OS USS to execute COBOL Check and copy generated test programs to MVS datasets.

# Set up Java environment
export JAVA_HOME=/usr/lpp/java/J17.0_64
export PATH="$JAVA_HOME/bin:$PATH"

# Check Java availability
java -version

# Set ZOWE_USERNAME from argument or environment (uppercase for MVS datasets)
ZOWE_USERNAME="${1:-$ZOWE_USERNAME}"
UPPER_USER=$(echo "$ZOWE_USERNAME" | tr '[:lower:]' '[:upper:]')
LOWER_USER=$(echo "$ZOWE_USERNAME" | tr '[:upper:]' '[:lower:]')

# Change to the cobolcheck directory
cd "/z/$LOWER_USER/cobolcheck" || exit 1
echo "Changed to $(pwd)"
ls -al

# Ensure testruns directory exists
mkdir -p testruns

# Function to run cobolcheck and copy generated test program to MVS dataset
run_cobolcheck() {
  program=$1
  echo "=========================================="
  echo "Running cobolcheck for $program"
  echo "=========================================="

  # Run cobolcheck
  java -jar bin/cobol-check-0.2.19.jar -p "$program"
  echo "Cobolcheck execution completed for $program"

  # Locate generated CC##99.CBL (in ./testruns/ or ./)
  if [ -f "testruns/CC##99.CBL" ]; then
    CC_FILE="testruns/CC##99.CBL"
  elif [ -f "CC##99.CBL" ]; then
    CC_FILE="CC##99.CBL"
  else
    echo "ERROR: CC##99.CBL not found for $program"
    return 1
  fi

  # Copy generated COBOL test program to MVS dataset
  if cp "$CC_FILE" "//'${UPPER_USER}.CBL(${program})'"; then
    echo "Copied $CC_FILE to ${UPPER_USER}.CBL(${program})"
  else
    echo "ERROR: Failed to copy $CC_FILE to ${UPPER_USER}.CBL(${program})"
    return 1
  fi
}

# Run for each program
for program in NUMBERS EMPPAY DEPTPAY; do
  run_cobolcheck "$program" || exit 1
done

echo "Mainframe operations completed successfully."
