import BihLaw.Defeasible

/-!
# BIH-3252: election of the municipal mayor in Kanton 10: the municipal council (Constitution of the canton čl. 62 tač. c) vs the voters (čl. 67)

Formalized in MH-2260.

Modelling choices.
* Situation: a municipality in the canton whose mayor is to be elected, because the term ends or because the office is vacant. Conduct: who elects, and who
  arranges the election. One office is filled by one election, so one body of electors elects. The dismissal ('smjenjivanje') of tač. c is not modelled.
* **What 'odgovorno je za … izbor' means.** Read here as: the council elects. Tač. b says 'organiziranje izbora' for the chair, tač. c only 'izbor'; the
  other items are the council's own acts. Čl. 67 of 1996, beside which tač. c was written, said 'Općinskog načelnika bira općinsko vijeće', and tač. c was never
  changed. The reading not taken, that the council only sees to it that the voters' election takes place (as FBiH Constitution čl. VI.5 st. 1,
  'stvara uvjete za izbor općinskog načelnika'), is `no_collision_if_council_only_arranges`.
* **Amendment IV (9/04)** rewrote čl. 67 and neither names nor deletes čl. 62 tač. c. Provisions of one act, amendments included, are not ordered by *lex
  posterior* (`docs/method/formalizing.md`), so it does not settle the pair. What the other view gives, the amendment counted as an act of its own, is
  `settled_if_amendment_is_a_later_act`.
-/

namespace BihLaw.Findings.Bih3252

open BihLaw

/-- Why a mayor is to be elected. -/
inductive Occasion where
  | termEnds
  | officeVacant
  deriving Repr, DecidableEq

inductive Body where
  | council
  | voters
  deriving Repr, DecidableEq

/-- An election of the mayor. -/
structure Election where
  /-- who elects -/
  electors : Body
  /-- who sees to it that the election takes place -/
  arrangedBy : Body
  deriving Repr, DecidableEq

/-- Čl. 62 tač. c: "Općinsko vijeće odgovorno je za: … c) izbor i smjenjivanje općinskog načelnika". Text of 1996. No condition. -/
def councilElects : Norm Occasion Election :=
  { source := { jurisdiction := .canton "10", rank := .constitution, act := "Ustav Hercegbosanske županije",
                gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
                article := "čl. 62 tač. c" }
    scope := fun _ => True
    deontic := .duty fun _ e => e.electors = .council }

/-- Čl. 67 (Amendment IV, 9/04): "Općinskog načelnika biraju demokratskim putem, birači na neposrednim i tajnim izborima na način utvrđen zakonom." The law
settles the manner, not who elects. No condition. -/
def votersElect : Norm Occasion Election :=
  { source := { jurisdiction := .canton "10", rank := .constitution, act := "Ustav Hercegbosanske županije",
                gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
                article := "čl. 67" }
    scope := fun _ => True
    deontic := .duty fun _ e => e.electors = .voters }

/-- Every election of a mayor is a collision. -/
theorem collide (o : Occasion) : Collide councilElects votersElect o :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun _ he => Body.noConfusion (he.1.symm.trans he.2)⟩

/-- The witness in words: the term of the mayor of a municipality in the canton ends and the next mayor is to be elected. Čl. 62 tač. c makes that election the
council's, čl. 67 the voters'. Both stand in one Constitution, have the same conditions and no clause on priority. -/
theorem conflict : GenuineConflict councilElects votersElect :=
  ⟨.termEnds, collide _,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading not taken: the council is only responsible for the election taking place. -/
def councilArranges : Norm Occasion Election :=
  { councilElects with deontic := .duty fun _ e => e.arrangedBy = .council }

theorem no_collision_if_council_only_arranges (o : Occasion) : ¬ Collide councilArranges votersElect o :=
  fun hc => hc.2.2 ⟨.voters, .council⟩ ⟨rfl, rfl⟩

/-- The other view of the amendment: Amendment IV as an act of its own, later than the text of 1996 (`base`, `amended`: any two dates in that order). -/
def base (d : Nat) : Norm Occasion Election := { councilElects with enacted := d }

def amended (e : Nat) : Norm Occasion Election :=
  { votersElect with enacted := e, source := { votersElect.source with act := "Amandman IV na Ustav Hercegbosanske županije" } }

theorem settled_if_amendment_is_a_later_act {d e : Nat} (h0 : 0 < d) (h : d < e) : Settled (amended e) (base d) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, (by decide : "Amandman IV na Ustav Hercegbosanske županije" ≠ "Ustav Hercegbosanske županije"), h0, h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ ⟨_, hn⟩ => hn trivial
  | posterior => exact Nat.lt_asymm h hp.2.2.2.2
  | superior =>
    rcases hp.1 with h | h | h
    · exact Nat.lt_irrefl _ h.2
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3252
