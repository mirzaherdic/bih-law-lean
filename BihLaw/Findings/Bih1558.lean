import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1558: language of the attorney's offices in Zapadnohercegovački kanton: Croatian (Zakon o pravobraniteljstvu čl. 6) vs Croatian and Bosnian are the canton's official languages (Ustav ŽZH čl. 10 st. 1)

Formalized in MH-1083.

Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj (Narodne novine ŽZH 13/07, 17/11, 21/17, 20/19):
* čl. 6: 'U pravobraniteljstvu je u uporabi hrvatski jezik i pismo latinica.'
* čl. 8: the offices are 'Županijsko pravobraniteljstvo' and 'Gradsko odnosno općinsko pravobraniteljstvo'.

Ustav Županije Zapadnohercegovačke, čl. 10 st. 1: 'Službeni jezici Županije su hrvatski i bošnjački jezik. Službeno pismo je
latinica.' Text of the cantonal Constitution: that of 1996 with its 52 amendments applied in the corpus (no official consolidated text).

Modelling choices.
* Situation: an official document an attorney's office of the canton draws up. Conduct: its language. Both texts name the Latin
  script, so the script is left out.
* **Reading of čl. 6.** As in BIH-1538: it names one language as the one in use in the office, with no exception, so a document in
  another is outside it. Read as naming only the usual working language it excludes nothing (`no_collision_if_not_exclusive`).
* **Reading of čl. 10 st. 1.** A permission: the article does not oblige an office to use both languages, but an official language of
  the canton is one in which its authority may act. That each office need not use both is no answer to this pair: čl. 6 shuts
  Bosnian out of the office.
* One legal order, two ranks. *Lex superior* names the norm to apply (`constitution_prevails`) but does not settle: a law against
  its constitution is a defect (`docs/method/formalizing.md`, "Priority data"; `unsettled_of_rank_ne`). That čl. 6 is later and
  special does not reach across ranks.
-/

namespace BihLaw.Findings.Bih1558

inductive Language where
  | croatian
  | bosnian
  | other
  deriving Repr, DecidableEq

/-- The offices of čl. 8. -/
inductive Office where
  | cantonal
  | cityOrMunicipal
  deriving Repr, DecidableEq

/-- An official document drawn up in an attorney's office of the canton. -/
structure Document where
  office : Office
  deriving Repr

/-- čl. 6: 'U pravobraniteljstvu je u uporabi hrvatski jezik i pismo latinica.' Conditions encoded: every attorney's office of
čl. 8. Compliant: Croatian. -/
def officeLanguage : Norm Document Language :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj",
        gazette := "Narodne novine Županije Zapadnohercegovačke 13/07, 17/11, 21/17, 20/19",
        article := "čl. 6" }
    scope := fun _ => True
    deontic := .duty fun _ l => l = .croatian }

/-- Ustav ŽZH čl. 10 st. 1 (quoted above). Conditions encoded: none beyond the situation type, an authority of the canton. Allowed:
either official language of the canton. -/
def officialLanguages : Norm Document Language :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution,
        act := "Ustav Županije Zapadnohercegovačke",
        gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11",
        article := "čl. 10 st. 1" }
    scope := fun _ => True
    deontic := .permission fun _ l => l = .croatian ∨ l = .bosnian }

/-- Witness: an opinion a deputy of the cantonal attorney writes for a cantonal body. -/
def witness : Document := { office := .cantonal }

theorem office_applies (d : Document) : officeLanguage.applies d :=
  Norm.applies_of_no_exceptions rfl trivial

theorem official_applies (d : Document) : officialLanguages.applies d :=
  Norm.applies_of_no_exceptions rfl trivial

theorem unsettled : ¬ Settled officeLanguage officialLanguages ∧ ¬ Settled officialLanguages officeLanguage :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- In any of the offices, a document in Bosnian is in an official language of the canton (Ustav ŽZH čl. 10 st. 1) and not in the
language in use there (čl. 6). -/
theorem conflict_everywhere (d : Document) : GenuineConflictAt officeLanguage officialLanguages d :=
  ⟨⟨office_applies _, official_applies _, ⟨.bosnian, .inr rfl, fun h => Language.noConfusion h⟩⟩, unsettled⟩

/-- The deputy writes the opinion in Bosnian: allowed by the canton's Constitution, excluded by čl. 6. -/
theorem conflict : GenuineConflict officeLanguage officialLanguages :=
  ⟨witness, conflict_everywhere witness⟩

/-- The canton's Constitution is the norm to apply. -/
theorem constitution_prevails (d : Document) : Prevails officialLanguages officeLanguage d :=
  (superior_beats_posterior (a := officialLanguages) (b := officeLanguage) rfl (by decide) (fun h => h) (fun h => h)
    (official_applies d) (office_applies d)).2

/-- Čl. 6 read as naming the usual working language without excluding the other official one. -/
def usualLanguage : Norm Document Language :=
  { officeLanguage with deontic := .duty fun _ l => l ≠ .other }

/-- Control: on that reading nothing collides. The finding rests on čl. 6 being exclusive. -/
theorem no_collision_if_not_exclusive (d : Document) : ¬ Collide usualLanguage officialLanguages d := by
  intro ⟨_, _, l, hp, hn⟩
  refine hn (fun h => ?_)
  subst h
  exact hp.elim (fun h => Language.noConfusion h) (fun h => Language.noConfusion h)

end BihLaw.Findings.Bih1558
