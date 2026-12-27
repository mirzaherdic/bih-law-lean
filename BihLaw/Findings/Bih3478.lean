import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3478: a creditor considerably harmed by the preference of another: six months to three years (RS čl. 254 st. 1) vs two to ten years (čl. 254 st. 3)

Krivični zakonik Republike Srpske (64/17 to 78/26, composed from the gazettes in corpus/; no official consolidated text). Formalized in MH-2468.

Modelling choices.
* Bands: a range is read as in BIH-0096, a permission to impose any sentence within it and a duty to stay within it. Čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison is three months at the least (čl. 46 st. 1).
* Mitigation (čl. 53, 54) lowers floors only. One act is no continued offence (čl. 57).
* 'Znatno ošteti' (st. 1) and 'znatna šteta' (st. 3) are read as one measure: one stem, no amounts, and the code writes 'velika' where it means another word (čl. 272a
  st. 2). Whether harm is considerable is an open term. If st. 3 meant a greater harm, it would be the special paragraph: `settled_if_greater_harm`.
* St. 3 names two results, considerable harm 'ili' the opening of restructuring or bankruptcy, of two offences (st. 1 and st. 2). These are different facts and are compared
  one by one (`docs/method/conflicts--fines-and-penalties.md`, MH-1247; BIH-2251). Compared whole, st. 1 would be the narrower one and prevail, and st. 3 would never
  apply to it: `settled_whole_paragraphs`.
* St. 3 could also be read to grade st. 1 only by the opening of proceedings and to leave the harm to st. 2, whose basic form asks for any harm. Every word would then have a
  use, but the text says 'djelom iz st. 1. i 2.' for both results. That reading: `no_collision_if_harm_grades_only_second`.
* If st. 3 took all its cases from st. 1, st. 1 would have none left: `first_paragraph_idle_if_graver_takes`. So st. 3 is not written as an exception.
* One article and one offence: čl. 56 has nothing to join.
-/

namespace BihLaw.Findings.Bih3478

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23",
    article }

/-- Conduct: the punishment fixed for the act: prison in months (0: none), and whether a fine is imposed. -/
structure Punishment where
  prison : Nat
  fine : Bool

/-- A person in a business entity acts while the entity cannot pay. -/
structure Case where
  /-- The person knows that the entity has become unable to pay (st. 1, 2). -/
  knowsInsolvency : Bool
  /-- By paying a debt or otherwise they put one creditor in a better position (st. 1). -/
  prefersCreditor : Bool
  /-- Another creditor is harmed by it. -/
  harmed : Bool
  /-- They cheat a creditor by an acknowledged false claim, a false contract or other deceit, with that aim, and harm the creditor (st. 2). -/
  cheats : Bool
  /-- Restructuring or bankruptcy proceedings were opened because of it (st. 3). -/
  proceedings : Bool

/-- 'Znatno ošteti' (st. 1), 'znatna šteta' (st. 3). -/
def considerable : OpenTerm Case :=
  { term := "znatno ošteti", source := kzSource "čl. 254 st. 1", decidedBy := "the criminal court"
    why := "the code gives no amount for considerable harm, in st. 1 or for the 'znatna šteta' of st. 3" }

/-- The conduct of st. 1 without its result. -/
def Prefers (s : Case) : Prop := s.knowsInsolvency = true ∧ s.prefersCreditor = true

/-- A creditor is considerably harmed. -/
def Harm (s : Case) : Prop := s.harmed = true ∧ considerable.Holds s

/-- Čl. 254 st. 1: 'Ko u subjektu privrednog poslovanja, znajući da je taj subjekt postao nesposoban za plaćanje, isplatom duga ili na drugi način stavi kojeg povjerioca u
povoljniji položaj i time znatno ošteti drugog povjerioca, kazniće se kaznom zatvora od šest mjeseci do tri godine.' The court must stay within the range; with mitigation a
fine may replace prison (čl. 54 st. 1 tač. 7), which the witness sentence does not touch. -/
def basic : Norm Case Punishment :=
  { source := kzSource "čl. 254 st. 1"
    scope := fun s => Prefers s ∧ Harm s
    deontic := .duty fun _ p => p.prison ≤ 36 ∧ (6 ≤ p.prison ∨ p.fine = true) }

/-- Čl. 254 st. 3, for an offence of st. 1 and the result of harm: 'Ako je djelom iz st. 1. i 2. ovog člana povjeriocu prouzrokovana znatna šteta … učinilac će se kazniti kaznom
zatvora od dvije do deset godina.' -/
def graver : Norm Case Punishment :=
  { source := kzSource "čl. 254 st. 3"
    scope := fun s => (Prefers s ∧ Harm s) ∧ Harm s
    deontic := .permission fun _ p => 24 ≤ p.prison ∧ p.prison ≤ 120 ∧ p.fine = false }

/-- Witness: a director who knows that the company cannot pay pays one supplier in full; another gets nothing. No proceedings are opened. -/
def witness : Case := { knowsInsolvency := true, prefersCreditor := true, harmed := true, cheats := false, proceedings := false }

/-- The witness in words: a director who knows that the company cannot pay its debts pays one supplier everything, and another supplier loses a claim whose loss the court holds
considerable. That is the offence of st. 1, and by the same harm the graver form of st. 3. Five years are allowed by st. 3 and above the ceiling of st. 1. The conditions are the
same, the act is one and no clause orders the paragraphs. -/
theorem conflict (h : Determined [considerable] witness) : GenuineConflict graver basic :=
  have hh : Harm witness := ⟨rfl, h _ (by simp)⟩
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨⟨rfl, rfl⟩, hh⟩, hh⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, hh⟩,
      ⟨60, false⟩, ⟨by decide, by decide, rfl⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => ⟨fun h => h.1, fun h => ⟨h, h.2⟩⟩) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- St. 3 if its 'znatna šteta' were a harm greater than the one of st. 1, by the measure `greater`. -/
def graverIfGreater (greater : Case → Prop) : Norm Case Punishment :=
  { graver with scope := fun s => (Prefers s ∧ Harm s) ∧ greater s }

/-- Then st. 3 is the special paragraph and prevails, as soon as some harm of st. 1 is not greater. -/
theorem settled_if_greater_harm (greater : Case → Prop) (t : Case) (ht : basic.scope t) (hn : ¬ greater t) :
    Settled (graverIfGreater greater) basic :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, t, ht, fun h => hn h.2⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 3 as one whole: an offence of st. 1 or st. 2, with considerable harm or proceedings opened. -/
def graverWhole : Norm Case Punishment :=
  { graver with
    scope := fun s => ((Prefers s ∧ Harm s) ∨ (s.knowsInsolvency = true ∧ s.cheats = true)) ∧ (Harm s ∨ s.proceedings = true) }

/-- Compared whole, st. 1 is the narrower paragraph and would always prevail. -/
theorem settled_whole_paragraphs : Settled basic graverWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl h, Or.inl h.2⟩,
      { witness with prefersCreditor := false, cheats := true, proceedings := true }, ⟨Or.inr ⟨rfl, rfl⟩, Or.inr rfl⟩,
      fun h => Bool.noConfusion h.1.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 3 if it graded an offence of st. 1 only by the opening of proceedings. -/
def graverOnlyByProceedings : Norm Case Punishment :=
  { graver with scope := fun s => (Prefers s ∧ Harm s) ∧ s.proceedings = true }

/-- Then nothing collides where no proceedings are opened, as in the witness. -/
theorem no_collision_if_harm_grades_only_second (s : Case) (h : s.proceedings = false) :
    ¬ Collide graverOnlyByProceedings basic s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2)

/-- St. 1 if st. 3 took its cases from it. -/
def basicIfGraverTakes : Norm Case Punishment :=
  { basic with exceptions := [{ source := kzSource "čl. 254 st. 3", holds := graver.scope }] }

/-- Then st. 1 would govern no case at all. -/
theorem first_paragraph_idle_if_graver_takes (s : Case) : ¬ basicIfGraverTakes.applies s :=
  fun ha => ha.2 _ (List.mem_singleton.2 rfl) ⟨ha.1, ha.1.2⟩

end BihLaw.Findings.Bih3478
