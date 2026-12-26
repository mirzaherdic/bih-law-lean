import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2402: misdemeanours laid down by regulations of the Indirect Taxation Authority: allowed (Zakon o PDV čl. 70 st. 3) vs only by laws and decisions of the Council of Ministers (state Zakon o prekršajima čl. 4)

Formalized in MH-1811. "ZPDV": Zakon o porezu na dodatu vrijednost (9/05 to 20/25); "ZP": Zakon o prekršajima (41/07 to 65/20).

* ZPDV čl. 70 st. 3: 'UIO može propisima izdatim u skladu s ovim zakonom propisati da svako fizičko lice koje krši odredbe propisa podliježe novčanoj kazni do
  3.000 KM, da odgovorno lice u pravnom licu podliježe novčanoj kazni do 5.000 KM i da svako pravno lice podliježe novčanoj kazni do 10.000 KM.' Čl. 71 st. 9:
  '"Propisi" znači propisi koje donese UIO prema ovom zakonu'; st. 14: 'UIO' is also its Governing Board.
* ZP čl. 4: 'Prekršaji se propisuju zakonima Bosne i Hercegovine i odlukama Vijeća ministara Bosne i Hercegovine (u daljnjem tekstu: zakoni i drugi propisi
  Bosne i Hercegovine).'

**The power was used**: the VAT rulebook (93/05) čl. 132, titled 'Prekršaji', issued by the Governing Board.

**Čl. 4 is a closed list.** It has no 'samo', but it answers the question which acts lay misdemeanours down, and its bracket fixes what the 'drugi propisi' of
čl. 1, 8, 9 and 19 st. 4 are: decisions of the Council of Ministers. A misdemeanour of another act would have no court (čl. 9) and no limit (čl. 19).

**A breach fined under čl. 70 st. 3 is a misdemeanour**: ZP čl. 2 st. 1 calls so the breach of rules on economic and financial business for which a sanction is
laid down; the rulebook uses the word.

**Dates.** ZPDV čl. 70 st. 3 has the words of 9/05 (in force 11. 3. 2005). Of its amendments 35/05, 100/08 and 33/17 (read at uino.gov.ba in MH-1811) and
46/23, 80/23 and 20/25, none changes čl. 70. ZP is of 41/07 (in force 12. 6. 2007). It has no clause on contrary laws and no transitional rule for them.

**Priority.** One legal order and rank. ZPDV is special (regulations under one law), ZP later and general: nothing settles the pair
(`unsettled_specialis_posterior`).

**The other reading.** The law itself may be held to lay the misdemeanour down, čl. 70 st. 3 naming the offenders and the highest fines, and the rulebook only
to fill it in; then ZP čl. 4 is met (`no_collision_if_law_lays_down`). Against it: čl. 70 st. 3 says that the Authority lays down ('propisati') the fine, and
which breach is fined, and whether any is, only the rulebook tells.
-/

namespace BihLaw.Findings.Bih2402

open BihLaw BihLaw.Patterns

/-- The form of an act of the institutions of BiH. -/
inductive Form where
  | law
  /-- 'odluka Vijeća ministara' -/
  | councilDecision
  /-- a regulation of the Indirect Taxation Authority or its Governing Board issued under the ZPDV -/
  | vatRegulation
  /-- a regulation of any other body, or under any other law -/
  | otherRegulation
  deriving DecidableEq, Repr

/-- The highest fines an act lays down for breaches of its provisions. -/
structure Fines where
  natural : Qty .fening
  responsible : Qty .fening
  legal : Qty .fening
  deriving DecidableEq, Repr

/-- What the act being made says on misdemeanours. -/
inductive Content where
  | noMisdemeanour
  | misdemeanour (fines : Fines)
  deriving DecidableEq, Repr

/-- ZPDV čl. 70 st. 3 with čl. 71 st. 9 and 14 (quoted above). Condition: a regulation of the Authority under the ZPDV. Allowed: fines for the breach of its
provisions within the three limits. -/
def authorityMay : Norm Form Content :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
                gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article := "čl. 70 st. 3" }
    enacted := 20050311
    scope := fun a => a = .vatRegulation
    deontic := .permission fun _ c =>
      ∃ f, c = .misdemeanour f ∧ f.natural ≤ km 3000 ∧ f.responsible ≤ km 5000 ∧ f.legal ≤ km 10000 }

/-- ZP čl. 4 (quoted above). It speaks of every act of the institutions of BiH, the situations here. Compliant: a misdemeanour only in a law or a decision of
the Council of Ministers. -/
def onlyLawsAndDecisions : Norm Form Content :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima", gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20",
                article := "čl. 4" }
    enacted := 20070612
    scope := fun _ => True
    deontic := .duty fun a c => c = .noMisdemeanour ∨ a = .law ∨ a = .councilDecision }

theorem collide : Collide authorityMay onlyLawsAndDecisions .vatRegulation := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    .misdemeanour ⟨km 3000, km 5000, km 10000⟩, ⟨_, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro h
  rcases h with h | h | h <;> cases h

theorem vat_special : PrevailsBy .specialis authorityMay onlyLawsAndDecisions :=
  ⟨rfl, rfl, fun _ _ => trivial, .law, trivial, fun h => Form.noConfusion h⟩

theorem zp_later : PrevailsBy .posterior onlyLawsAndDecisions authorityMay :=
  ⟨rfl, rfl, by show ("Zakon o prekršajima" : String) ≠ _; decide, by decide, by show 20050311 < 20070612; decide⟩

/-- The Governing Board makes a rulebook under the ZPDV that fines the breach of its own provisions, as čl. 132 of the rulebook 93/05 does. The ZPDV allows it;
by the ZP a misdemeanour is laid down by a law or a decision of the Council of Ministers. -/
theorem conflict : GenuineConflict authorityMay onlyLawsAndDecisions :=
  ⟨.vatRegulation, collide, unsettled_specialis_posterior vat_special zp_later⟩

/-! ## The reading not taken -/

/-- ZP čl. 4 where a law that names the offenders and the highest fines is held to lay the misdemeanour down itself. -/
def metByFrameInLaw : Norm Form Content :=
  { onlyLawsAndDecisions with deontic := .duty fun a c => c = .noMisdemeanour ∨ a = .law ∨ a = .councilDecision ∨ a = .vatRegulation }

theorem no_collision_if_law_lays_down (a : Form) : ¬ Collide authorityMay metByFrameInLaw a :=
  fun ⟨ha, _, _, _, hn⟩ => hn (Or.inr (Or.inr (Or.inr ha.1)))

end BihLaw.Findings.Bih2402
