(**********************************************************************)
(*                                                                            *)
(*                                                        :::      ::::::::   *)
(*   polynomial_parser.mly                              :+:      :+:    :+:   *)
(*                                                    +:+ +:+         +:+     *)
(*   By: frdescam <marvin@42.fr>                    +#+  +:+       +#+        *)
(*                                                +#+#+#+#+#+   +#+           *)
(*   Created: 2023/02/06 20:11:39 by frdescam          #+#    #+#             *)
(*   Updated: 2024/01/01 00:00:00 by frdescam         ###   ########.fr       *)
(*                                                                            *)
(**********************************************************************)

%{
  open Types
%}

(* Token declarations *)
%token <int> INT
%token <float> FLOAT
%token PLUS MINUS TIMES POWER EQUAL VAR EOF

(* Type declarations for non-terminals *)
%type <polynomial_term> term
%type <polynomial_term list> terms_list
%type <float> number
%start <polynomial> parse

%%

(* Grammar rules *)

(* Top-level parse rule: equation with optional right-hand side *)
parse:
  | tl = terms_list EOF 
    { {
        left_terms = tl;
        right_terms = [];
        reduced_form = [];
        degree = 0;
        discriminant = None;
        solution_1 = None;
        solution_2 = None
      }
    }
  | tl = terms_list EQUAL tr = terms_list EOF 
    { {
        left_terms = tl;
        right_terms = tr;
        reduced_form = [];
        degree = 0;
        discriminant = None;
        solution_1 = None;
        solution_2 = None
      }
    }

(* List of terms *)
terms_list:
  | l = list(term) { l }

(* Term can be signed or unsigned *)
term:
  | t = signed_term { t }
  | t = unsigned_term { t }

(* Signed terms (with explicit + or -) *)
signed_term:
  | PLUS t = term { t }
  | MINUS t = term { { t with coefficient = -. t.coefficient } }

(* Unsigned terms (various forms) *)
unsigned_term:
  (* Coefficient * x^exponent *)
  | c = number TIMES VAR POWER e = INT { { coefficient = c; exponent = e } }
  | TIMES VAR POWER e = INT { { coefficient = 1.; exponent = e } }
  
  (* Coefficient * x *)
  | c = number TIMES VAR { { coefficient = c; exponent = 1 } }
  | TIMES VAR { { coefficient = 1.; exponent = 1 } }
  
  (* Coefficient * x^exponent (without explicit *) *)
  | c = number VAR POWER e = INT { { coefficient = c; exponent = e } }
  | VAR POWER e = INT { { coefficient = 1.; exponent = e } }
  
  (* Coefficient * x (without explicit *) *)
  | c = number VAR { { coefficient = c; exponent = 1 } }
  | VAR { { coefficient = 1.; exponent = 1 } }
  
  (* Constant term *)
  | c = number { { coefficient = c; exponent = 0 } }

(* Number can be integer or floating point *)
number:
  | i = INT { float_of_int i }
  | f = FLOAT { f }
