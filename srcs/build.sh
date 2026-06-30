#!/bin/bash

# Polynomial Equation Solver - Build Script
# Usage: ./build.sh

# Clean up previous build artifacts
echo "Cleaning up..."
rm -f *.cmi *.cmo *.cmx *.o polynomial_resolver

# Compile type definitions
echo "Compiling types..."
ocamlopt -c types.ml || exit 1

# Generate parser from grammar
echo "Generating parser..."
menhir polynomial_parser.mly --infer || exit 1

# Compile parser interface
echo "Compiling parser interface..."
ocamlopt -c polynomial_parser.mli || exit 1

# Generate lexer from lexer definition
echo "Generating lexer..."
ocamllex polynomial_lexer.mll || exit 1

# Compile lexer
echo "Compiling lexer..."
ocamlopt -c polynomial_lexer.ml || exit 1

# Compile parser
echo "Compiling parser..."
ocamlopt -c polynomial_parser.ml || exit 1

# Compile main module
echo "Compiling main module..."
ocamlopt -c main.ml || exit 1

# Link all modules into executable
echo "Linking..."
ocamlopt -o polynomial_resolver \
  polynomial_lexer.cmx \
  polynomial_parser.cmx \
  types.cmx \
  main.cmx

if [ $? -eq 0 ]; then
  echo "Build successful!"
  echo "Usage: ./polynomial_resolver \"<equation>\""
  echo "Examples:"
  echo "  ./polynomial_resolver \"5 * X^2 + 3 * X + 2 = 0\""
  echo "  ./polynomial_resolver \"X^2 - 4 = 0\""
  echo "  ./polynomial_resolver \"2 * X + 3 = 0\""
else
  echo "Build failed!"
  exit 1
fi