#!/bin/bash

# Polynomial Equation Solver - Build Script

# Compile with ocamlopt for native code
echo "Building polynomial resolver..."

ocamlopt -c types.ml
menhir polynomial_parser.mly --infer
ocamlopt -c polynomial_parser.mli
ocamllex polynomial_lexer.mll
ocamlopt -c polynomial_lexer.ml
ocamlopt -c polynomial_parser.ml
ocamlopt -c main.ml
ocamlopt -o polynomial_resolver polynomial_lexer.cmx polynomial_parser.cmx main.cmx types.cmx

echo "Build complete! Run with: ./polynomial_resolver \"<equation>\""
