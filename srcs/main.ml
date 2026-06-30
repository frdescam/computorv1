(**********************************************************************)
(*                                                                            *)
(*                                                        :::      ::::::::   *)
(*   main.ml                                            :+:      :+:    :+:   *)
(*                                                    +:+ +:+         +:+     *)
(*   By: frdescam <marvin@42.fr>                    +#+  +:+       +#+        *)
(*                                                +#+#+#+#+#+   +#+           *)
(*   Created: 2022/11/27 23:10:10 by frdescam          #+#    #+#             *)
(*   Updated: 2024/01/01 00:00:00 by frdescam         ###   ########.fr       *)
(*                                                                            *)
(**********************************************************************)

open Complex
open Types

(** {1:error_handling Error Handling} *)

let exit_with_error message =
  print_endline message;
  exit 1

(** {1:parsing Input Parsing} *)

let parse_input () =
  try
    let polynomial_string = Sys.argv.(1) in
    let lexbuf = Lexing.from_string polynomial_string in
    Polynomial_parser.parse Polynomial_lexer.lex lexbuf
  with _ -> exit_with_error "Syntax error"

(** {1:polynomial_operations Polynomial Operations} *)

(** Add missing terms (x^0, x^1, x^2) to ensure consistent output format *)
let add_default_terms polynomial =
  let reduced_form = polynomial.reduced_form in
  let degree = polynomial.degree in
  
  (* Helper function to check if exponent exists *)
  let has_exponent exp = List.exists (fun {exponent; _} -> exponent = exp) reduced_form in
  
  (* Add x^0 term if missing *)
  let reduced_form = if not (has_exponent 0) then {coefficient = 0.; exponent = 0} :: reduced_form else reduced_form in
  
  (* Add x^1 term if missing and degree > 0 *)
  let reduced_form = if degree > 0 && not (has_exponent 1) then {coefficient = 0.; exponent = 1} :: reduced_form else reduced_form in
  
  (* Add x^2 term if missing and degree > 1 *)
  let reduced_form = if degree > 1 && not (has_exponent 2) then {coefficient = 0.; exponent = 2} :: reduced_form else reduced_form in
  
  (* Sort by exponent descending *)
  let reduced_form = List.sort (fun {exponent=e1; _} {exponent=e2; _} -> compare e2 e1) reduced_form in
  { polynomial with reduced_form = reduced_form }

(** Find the degree of a polynomial from its reduced form *)
let find_degree polynomial =
  let degree = match polynomial.reduced_form with
    | [] -> 0
    | hd :: _ -> hd.exponent
  in
  { polynomial with degree = degree }

(** Reduce polynomial by moving all terms to left side and combining like terms *)
let reduce_polynomial polynomial =
  (* Move right terms to left with negated coefficients *)
  let all_terms = 
    polynomial.left_terms @ 
    List.map (fun {coefficient; exponent} -> {coefficient = -.coefficient; exponent}) 
      polynomial.right_terms
  in
  
  (* Group terms by exponent and sum coefficients *)
  let grouped_terms = 
    List.fold_left (fun acc term ->
      let exponent = term.exponent in
      let same, other = List.partition (fun t -> t.exponent = exponent) acc in
      let coefficient = 
        List.fold_left (fun acc {coefficient; _} -> acc +. coefficient) 0. (term :: same)
      in
      (* Remove terms with zero coefficient *)
      if coefficient = 0. then other else {coefficient; exponent} :: other
    ) [] all_terms
  in
  
  (* Sort by exponent descending *)
  let reduced_terms = List.sort (fun {exponent=e1; _} {exponent=e2; _} -> compare e2 e1) grouped_terms in
  { polynomial with reduced_form = reduced_terms }

(** {1:solvers Polynomial Solvers} *)

(** Solve degree 0 polynomial (constant equation: a = 0) *)
let solve_degree_0 polynomial =
  let a = (List.nth polynomial.reduced_form 0).coefficient in
  {
    polynomial with 
    solution_1 = Some (if a = 0. then AllReal else NoSolutions)
  }

(** Solve degree 1 polynomial (linear: ax + b = 0) *)
let solve_degree_1 polynomial =
  let a = (List.nth polynomial.reduced_form 0).coefficient in
  let b = (List.nth polynomial.reduced_form 1).coefficient in
  {
    polynomial with 
    solution_1 = Some (Solution {re = (-.b /. a); im = 0.})
  }

(** Compute discriminant for degree 2 polynomial (ax^2 + bx + c = 0) *)
let compute_discriminant polynomial =
  let a = (List.nth polynomial.reduced_form 0).coefficient in
  let b = (List.nth polynomial.reduced_form 1).coefficient in
  let c = (List.nth polynomial.reduced_form 2).coefficient in
  {
    polynomial with 
    discriminant = Some (b *. b -. 4. *. a *. c)
  }

(** Solve degree 2 polynomial with discriminant = 0 (one real root) *)
let solve_degree_2_discriminant_zero polynomial =
  let a = (List.nth polynomial.reduced_form 0).coefficient in
  let b = (List.nth polynomial.reduced_form 1).coefficient in
  {
    polynomial with 
    solution_1 = Some (Solution {re = (-.b /. (2. *. a)); im = 0.})
  }

(** Solve degree 2 polynomial with discriminant < 0 (complex conjugate roots) *)
let solve_degree_2_discriminant_negative polynomial =
  let a = (List.nth polynomial.reduced_form 0).coefficient in
  let b = (List.nth polynomial.reduced_form 1).coefficient in
  let discriminant = match polynomial.discriminant with Some d -> d | None -> 0. in
  {
    polynomial with
    solution_1 = Some (Solution {
      re = (-.b /. (2. *. a));
      im = (Stdlib.sqrt (abs_float discriminant) /. (2. *. a))
    });
    solution_2 = Some (Solution {
      re = (-.b /. (2. *. a));
      im = (-.(Stdlib.sqrt (abs_float discriminant)) /. (2. *. a))
    })
  }

(** Solve degree 2 polynomial with discriminant > 0 (two distinct real roots) *)
let solve_degree_2_discriminant_positive polynomial =
  let a = (List.nth polynomial.reduced_form 0).coefficient in
  let b = (List.nth polynomial.reduced_form 1).coefficient in
  let discriminant = match polynomial.discriminant with Some d -> d | None -> 0. in
  {
    polynomial with
    solution_1 = Some (Solution {
      re = ((-.b -. Stdlib.sqrt discriminant) /. (2. *. a));
      im = 0.
    });
    solution_2 = Some (Solution {
      re = ((-.b +. Stdlib.sqrt discriminant) /. (2. *. a));
      im = 0.
    })
  }

(** Solve degree 2 polynomial *)
let solve_degree_2 polynomial =
  let polynomial = compute_discriminant polynomial in
  match polynomial.discriminant with
  | Some d when d < 0. -> solve_degree_2_discriminant_negative polynomial
  | Some d when d > 0. -> solve_degree_2_discriminant_positive polynomial
  | _ -> solve_degree_2_discriminant_zero polynomial

(** Solve polynomial based on its degree *)
let solve_polynomial polynomial =
  match polynomial.degree with
  | 0 -> solve_degree_0 polynomial
  | 1 -> solve_degree_1 polynomial
  | 2 -> solve_degree_2 polynomial
  | _ -> exit_with_error "Error: polynomials after 2nd degree aren't supported"

(** {1:display Display Functions} *)

(** Format a complex number as a string *)
let format_complex c =
  let re = c.re in
  let im = c.im in
  if im = 0. then Printf.sprintf "%f" re
  else
    let operator = if im > 0. then "+" else "-" in
    let im = abs_float im in
    Printf.sprintf "%f %s %fi" re operator (string_of_float im)

(** Display a solution *)
let print_solution solution =
  match solution with
  | Solution c -> print_endline (format_complex c)
  | AllReal -> print_endline "All real numbers are solution of this polynomial."
  | NoSolutions -> print_endline "There is no solution to this polynomial."

(** Format a polynomial term as a string *)
let format_term term =
  let coeff = term.coefficient in
  let exp = term.exponent in
  
  (* Handle coefficient *)
  let coeff_str =
    if coeff = 0. then ""
    else if coeff = 1. && exp > 0 then ""
    else if coeff = -1. && exp > 0 then "-"
    else if coeff > 0. then "+ " ^ (string_of_float (abs_float coeff))
    else "- " ^ (string_of_float (abs_float coeff))
  in
  
  (* Handle variable and exponent *)
  let var_str =
    if exp = 0 then ""
    else if exp = 1 then "x"
    else "x^" ^ (string_of_int exp)
  in
  
  (* Combine parts *)
  if coeff = 0. then "0"
  else if String.length coeff_str = 0 && String.length var_str > 0 then var_str
  else if String.length var_str = 0 then coeff_str
  else coeff_str ^ var_str

(** Display the reduced form of a polynomial *)
let print_reduced_form polynomial =
  print_string "Reduced form: ";
  List.iter (fun term ->
    print_string (format_term term);
    print_string " "
  ) polynomial.reduced_form;
  print_newline ()

(** Display the discriminant *)
let print_discriminant polynomial =
  match polynomial.discriminant with
  | Some d -> Printf.printf "Discriminant: %f\n" d
  | None -> ()

(** Display all solutions *)
let print_solutions polynomial =
  match polynomial.solution_1 with
  | Some NoSolutions -> print_endline "There is no solution to this polynomial."
  | Some AllReal -> print_endline "All real numbers are solution of this polynomial."
  | Some (Solution s) -> 
      print_string "x1: ";
      print_endline (format_complex s)
  | None -> ();
  
  match polynomial.solution_2 with
  | Some (Solution s) -> 
      print_string "x2: ";
      print_endline (format_complex s)
  | _ -> ()

(** Display the complete resolved polynomial *)
let print_resolved_polynomial polynomial =
  print_reduced_form polynomial;
  print_discriminant polynomial;
  print_solutions polynomial

(** {1:main Main Function} *)

let _ =
  if Array.length Sys.argv != 2 then
    exit_with_error "Error: invalid argument count. Usage: ./polynomial_resolver \"<equation>\""
  
  let polynomial =
    parse_input ()
    |> reduce_polynomial
    |> find_degree
    |> add_default_terms
    |> solve_polynomial
  in
  print_resolved_polynomial polynomial