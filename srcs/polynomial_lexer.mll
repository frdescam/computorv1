(**********************************************************************)
(*                                                                            *)
(*                                                        :::      ::::::::   *)
(*   polynomial_lexer.mll                               :+:      :+:    :+:   *)
(*                                                    +:+ +:+         +:+     *)
(*   By: frdescam <marvin@42.fr>                    +#+  +:+       +#+        *)
(*                                                +#+#+#+#+#+   +#+           *)
(*   Created: 2023/02/16 19:09:56 by frdescam          #+#    #+#             *)
(*   Updated: 2024/01/01 00:00:00 by frdescam         ###   ########.fr       *)
(*                                                                            *)
(**********************************************************************)

{
  open Polynomial_parser
}

(* Regular expressions for tokens *)
let digit = ['0'-'9']
let decimal = digit+
let floating = '-'? decimal '.' decimal
let integer = '-'? decimal

(* Lexer rules *)
rule lex = parse
  | [' ' '\t']           { lex lexbuf }          (* Skip whitespace *)
  | integer as i         { INT(int_of_string i) } (* Integer literal *)
  | floating as f        { FLOAT(float_of_string f) } (* Floating point literal *)
  | '+'                  { PLUS }                 (* Addition operator *)
  | '-'                  { MINUS }                (* Subtraction operator *)
  | '*'                  { TIMES }                (* Multiplication operator *)
  | '^'                  { POWER }                (* Exponentiation operator *)
  | '='                  { EQUAL }                (* Equality operator *)
  | ['x' 'X']            { VAR }                  (* Variable x *)
  | '\n'                 { EOF }                  (* Newline (end of input) *)
  | eof                  { EOF }                  (* End of file *)
