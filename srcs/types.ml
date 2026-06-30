(**********************************************************************)
(*                                                                            *)
(*                                                        :::      ::::::::   *)
(*   types.ml                                           :+:      :+:    :+:   *)
(*                                                    +:+ +:+         +:+     *)
(*   By: frdescam <marvin@42.fr>                    +#+  +:+       +#+        *)
(*                                                +#+#+#+#+#+   +#+           *)
(*   Created: 2023/02/23 11:39:56 by frdescam          #+#    #+#             *)
(*   Updated: 2024/01/01 00:00:00 by frdescam         ###   ########.fr       *)
(*                                                                            *)
(**********************************************************************)

(** Type definitions for the polynomial solver *)

(** A term in a polynomial: coefficient * x^exponent *)
type polynomial_term = {
  coefficient : float;  (** The coefficient of the term *)
  exponent : int       (** The exponent of x *)
}

(** Solution types for polynomial equations *)
type solution =
  | Solution of Complex.t      (** A specific complex solution *)
  | AllReal                   (** All real numbers are solutions (0 = 0) *)
  | NoSolutions               (** No solutions exist (e.g., 1 = 0) *)

(** Complete polynomial representation *)
type polynomial = {
  left_terms : polynomial_term list;    (** Terms on the left side of equation *)
  right_terms : polynomial_term list;   (** Terms on the right side of equation *)
  reduced_form : polynomial_term list;  (** Reduced form: left - right, combined like terms *)
  degree : int;                        (** Degree of the polynomial (highest exponent) *)
  discriminant : float option;          (** Discriminant for degree 2 polynomials *)
  solution_1 : solution option;         (** First solution *)
  solution_2 : solution option          (** Second solution (for degree 2) *)
}