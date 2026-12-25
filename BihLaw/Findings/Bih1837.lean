import BihLaw.Defeasible

/-!
# BIH-1837: notice of marriage without an extract from the register of births: the party must enclose it (FBiH Uputstvo o načinu vođenja matičnih knjiga tač. 26 st. 5), and the body must obtain the proof itself (FBiH Zakon o matičnim knjigama čl. 6 st. 3)

Formalized in MH-1345, on the shape of BIH-1740 (the family law against the same paragraph). A ministry's instruction against the law it is issued
under: Uputstvo o načinu vođenja matičnih knjiga (Službene novine Federacije BiH 51/13; st. 5 added by 6/15, published 28. 1. 2015, in force the
next day) and Zakon o matičnim knjigama (ZMK; 37/12, in force 11. 5. 2012; 80/14 did not change čl. 6).

* Tač. 26 st. 5: 'Izuzetno od odredbe stava 1. ove tačke, kada se podnosi prijava za sklapanje braka, stranka je dužna uz zahtjev priložiti
  izvod iz matične knjige rođenih, kako je utvrđeno u članu 17. Porodičnog zakona Federacije Bosne i Hercegovine.' St. 1 and 2 are
  about obtaining proof ex officio.
* ZMK čl. 6 st. 3: 'Kada organi uprave i drugi organi ili pravna lica rješavaju po zahtjevu građana ili po službenoj dužnosti o određenim
  pravima i dužnostima građana, a za rješavanje tih zahtjeva potrebne su činjenice ili podaci iz matičnih knjiga, dužni su dokaz o tim
  činjenicama i podacima pribaviti po službenoj dužnosti od organa uprave općine i grada nadležnog za matične knjige …'

**Decided as in BIH-1740**: the registrar who allows or refuses the marriage decides on a right of the couple, and a body that makes the citizen
bring the extract has not taken the proof on itself. Here the burden is not in doubt: 'stranka je dužna'. The instruction calls its rule
an exception to obtaining the proof ex officio; the ZMK has no such exception.

**Priority.** The ranks differ, so neither *lex specialis* nor *lex posterior* reaches the pair, and no clause of the law gives way to the
instruction. The law is to be applied (`law_prevails`); the clash stays as subordinate illegality. Unlike BIH-1740, the result does not
depend on comparing extract by extract.

**What this rests on.** (1) Ex officio excludes the demand (`apart_if_both_may_be_done` on the other reading). (2) The family law does not
displace ZMK čl. 6 st. 3. BIH-1740 finds that no rule orders these two laws; if the family law did prevail, the instruction would only repeat
the rule in force (`not_genuine_if_family_law_displaces`). The instruction's reference to it does not order the two laws.

Modelling choices. A situation is a request of a citizen before a body, about one person's birth data, with no extract in the file.
-/

namespace BihLaw.Findings.Bih1837

open BihLaw

/-- What is asked of the body. -/
inductive Matter where
  /-- to be married: the notice of marriage -/
  | marriageNotice
  /-- another right, for which facts from the register of births are needed or not -/
  | other (needsBirthData : Bool)
  deriving DecidableEq, Repr

/-- A request with no extract from the register of births in the file. -/
structure Request where
  matter : Matter
  /-- the birth is entered in a register kept by a municipality or city in the Federation -/
  federationRegister : Bool
  deriving Repr

/-- Facts from the register of births are needed; for the notice of marriage tač. 26 st. 5 itself asks for them. -/
def Request.needsBirthData (r : Request) : Prop :=
  match r.matter with
  | .marriageNotice => True
  | .other b => b = true

/-- What the body does about the missing proof. -/
structure Handling where
  /-- requires the citizen to supply the extract -/
  requiresOfCitizen : Bool
  /-- obtains the proof itself from the body that keeps the register -/
  obtainsItself : Bool
  deriving Repr

/-- Tač. 26 st. 5 (quoted above). Condition encoded: a notice of marriage. Compliant: the extract is required of the party. -/
def enclosure : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Uputstvo o načinu vođenja matičnih knjiga",
        gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15", article := "čl. 26 st. 5" }
    enacted := 20150129
    scope := fun r => r.matter = .marriageNotice
    deontic := .duty fun _ h => h.requiresOfCitizen = true }

/-- ZMK čl. 6 st. 3 (quoted above). Conditions encoded: a body decides on a citizen's request (every situation); facts from the registers are
needed for it; a municipality or city in the Federation keeps the register. Compliant: the body obtains the proof itself and does not put it
on the citizen. -/
def exOfficio : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
        gazette := "Službene novine Federacije BiH 37/12, 80/14", article := "čl. 6 st. 3" }
    enacted := 20120511
    scope := fun r => r.needsBirthData ∧ r.federationRegister = true
    deontic := .duty fun _ h => h.obtainsItself = true ∧ h.requiresOfCitizen = false }

/-- Notice of marriage in Tuzla; the bride's birth is entered in Mostar. -/
def witness : Request := { matter := .marriageNotice, federationRegister := true }

theorem collide : Collide enclosure exOfficio witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩,
    fun _ h => Bool.noConfusion (h.2.2.symm.trans h.1)⟩

/-- The witness in words: a couple gives notice of marriage in Tuzla without the bride's extract from the register of births, kept in
Mostar. The instruction makes the party enclose it; the law makes the body that decides obtain the proof from Mostar itself. It cannot both
require the extract of the party and take the proof on itself. A bylaw against its law is not settled by any reconciling rule. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails exOfficio enclosure witness := by
  refine ⟨collide.2.1, collide.1, ⟨.superior, Or.inl ⟨rfl, by unfold Rank.Above; decide⟩, fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by unfold SameRank; decide)
  | posterior => exact absurd hp.2.1 (by unfold SameRank; decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by unfold Rank.Above; decide)
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- ZMK čl. 6 st. 3 under a reading **not** taken: the body obtains the proof, whatever it asks of the citizen besides. -/
def exOfficioBeside : Norm Request Handling :=
  { exOfficio with deontic := .duty fun _ h => h.obtainsItself = true }

theorem apart_if_both_may_be_done (r : Request) : ¬ Collide enclosure exOfficioBeside r :=
  fun ⟨_, _, h⟩ => h { requiresOfCitizen := true, obtainsItself := true } ⟨rfl, rfl⟩

/-- ZMK čl. 6 st. 3 if, against BIH-1740, the family law (čl. 17 st. 2) took the notice of marriage out of it. -/
def exOfficioUnlessMarriage : Norm Request Handling :=
  { exOfficio with
    exceptions :=
      [{ source :=
          { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
            gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)",
            article := "čl. 17 st. 2" }
         holds := fun r => r.matter = .marriageNotice }] }

theorem not_genuine_if_family_law_displaces : ¬ GenuineConflict enclosure exOfficioUnlessMarriage :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h.1.1.1⟩) h

/-- Control: for a birth entered outside the Federation the law says nothing, and the party encloses the extract. -/
theorem apart_without_register (r : Request) (h : r.federationRegister = false) : ¬ Collide enclosure exOfficio r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2)

end BihLaw.Findings.Bih1837
