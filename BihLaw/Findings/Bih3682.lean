import BihLaw.Defeasible

/-!
# BIH-3682: permission to marry decided by a judicial associate (FBiH Zakon o vanparničnom postupku čl. 16 st. 3) vs by a single judge (Porodični zakon čl. 313)

Formalized in MH-2457. Zakon o vanparničnom postupku (ZVP): Službene novine Federacije BiH 2/98, 39/04, 73/05, 11/21; čl. 16 st. 3 and 4 were added by 73/05 (published
28. 12. 2005, in force the next day). Porodični zakon Federacije Bosne i Hercegovine (PZ): 35/05 (published 20. 6. 2005, in force on the eighth day, 28. 6. 2005, applied six months later,
čl. 388), 41/05, 31/14, 32/19.

* ZVP čl. 16 st. 3: 'U postupcima proglašenja nestalih osoba umrlim i dokazivanja smrti, dozvole za zaključivanje braka, raspravljanja zaostavštine, upravljanja i korištenja zajedničkim
  stvarima, uređenja međa, čuvanja isprava i sudskoga depozita, kao i u drugim postupcima, ako je to propisano posebnim zakonom, može postupati i odlučivati stručni suradnik.'
* PZ čl. 313: '(1) U vanparničnom postupku u prvom stepenu odlučuje sudija pojedinac. (2) Izjave učesnika u postupku, date van ročišta, može na zapisnik uzeti i stručni saradnik.'
* PZ čl. 312: 'Vanparnični postupak provodi se prema odredbama Zakona o vanparničnom postupku, ako ovim Zakonom nije drukčije određeno.' Čl. 268 st. 2 says the same for all procedures of
  that part of the law. Permission to marry is one of its non-contentious procedures (čl. 340–348; čl. 11 st. 2, 14 st. 2, 15 st. 2).

**Priority.** Čl. 312 puts the PZ's own rules before those of the ZVP; the ZVP's paragraph is the later one. The two point opposite ways (`docs/method/conflicts.md`: where only the earlier
law has a clause, a later law without one stays a finding, BIH-1600). If čl. 312 did not reach the later amendment, the ZVP would prevail (`settled_if_clause_not_prospective`).

**No clause on the other side.** ZVP čl. 16 st. 1 ('ako zakonom nije drugačije određeno') gives way to other laws, but st. 3 has no such words. The words 'ako je to propisano posebnim
zakonom' belong to the 'drugi postupci', not to those st. 3 names. The law on courts (čl. 43 st. 2) lets an associate decide 'kada je to predviđeno zakonom' and so refers back to these laws.

**Specialis does not order them.** The ZVP lists several procedures the PZ does not govern, and the PZ governs others the ZVP does not list (`not_special`). Read item by item, the ZVP's
item on permission to marry is narrower than PZ čl. 313, and points the same way as the later date (`item_also_special`).
-/

namespace BihLaw.Findings.Bih3682

/-- The non-contentious procedures at first instance that the two provisions tell apart. -/
inductive Procedure where
  /-- 'dozvole za zaključivanje braka'; PZ čl. 340 -/
  | marriagePermission
  /-- another procedure of the PZ's part on non-contentious procedure -/
  | otherFamily
  /-- another procedure that ZVP čl. 16 st. 3 names (declaration of death, estate, shared things, boundaries, deposit) -/
  | otherNamed
  /-- any other -/
  | other
  deriving Repr, DecidableEq

/-- Who makes the ruling at first instance. -/
inductive Decider where
  | judge
  | associate
  deriving Repr, DecidableEq

def zvpSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o vanparničnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 39/04, 73/05, 11/21", article := "čl. 16 st. 3" }

def pzSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article := "čl. 313 st. 1, 2" }

/-- ZVP čl. 16 st. 3 (quoted above). Condition: one of the procedures it names. 'Može': the judge or the associate may decide. -/
def associateMay : Norm Procedure Decider :=
  { source := zvpSource
    enacted := 20051229
    scope := fun p => p = .marriagePermission ∨ p = .otherNamed
    deontic := .permission fun _ _ => True }

/-- PZ čl. 313 (quoted above). Condition: a non-contentious procedure of the PZ. Compliant: the single judge decides; st. 2 leaves the associate only statements given outside a hearing.
Čl. 312 and 268 st. 2 put this rule before those of the ZVP. -/
def judgeDecides : Norm Procedure Decider :=
  { source := pzSource
    enacted := 20050628
    scope := fun p => p = .marriagePermission ∨ p = .otherFamily
    overrides := fun src => src.act = "Zakon o vanparničnom postupku"
    deontic := .duty fun _ d => d = .judge }

/-- Čl. 312 of the PZ points to the PZ. -/
theorem clause_for_family_law : PrevailsBy .express judgeDecides associateMay :=
  Or.inr ⟨rfl, rfl, rfl⟩

/-- *Lex posterior* points to the ZVP. -/
theorem later_amendment : PrevailsBy .posterior associateMay judgeDecides :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem unsettled : ¬ Settled associateMay judgeDecides ∧ ¬ Settled judgeDecides associateMay :=
  ⟨fun h => h.2 .express clause_for_family_law, fun h => h.2 .posterior later_amendment⟩

/-- The witness in words: a girl of 16 asks the municipal court for permission to marry (PZ čl. 15 st. 2) and an associate of the court makes the ruling. ZVP čl. 16 st. 3 names this
procedure and allows it; PZ čl. 313 has the single judge decide. -/
theorem conflict : GenuineConflict associateMay judgeDecides :=
  ⟨.marriagePermission,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      .associate, trivial, fun h => Decider.noConfusion h⟩,
    unsettled⟩

/-- Neither norm is the narrower: the estate falls under the ZVP's list only, parental care under the PZ only. -/
theorem not_special : ¬ MoreSpecific associateMay judgeDecides ∧ ¬ MoreSpecific judgeDecides associateMay :=
  ⟨not_moreSpecific_of (t := Procedure.otherNamed) (Or.inr rfl) (fun h => by cases h <;> contradiction),
    not_moreSpecific_of (t := Procedure.otherFamily) (Or.inr rfl) (fun h => by cases h <;> contradiction)⟩

/-- The ZVP's item on permission to marry taken by itself. -/
def associateMayMarriage : Norm Procedure Decider := { associateMay with scope := fun p => p = .marriagePermission }

/-- Read item by item, the ZVP is also the more special; the clause of the PZ still points the other way. -/
theorem item_also_special :
    PrevailsBy .specialis associateMayMarriage judgeDecides ∧ GenuineConflict associateMayMarriage judgeDecides := by
  refine ⟨⟨rfl, rfl, fun _ h => Or.inl h, .otherFamily, Or.inr rfl, fun h => Procedure.noConfusion h⟩, .marriagePermission,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (Or.inl rfl), .associate, trivial, fun h => Decider.noConfusion h⟩,
    fun h => h.2 .express clause_for_family_law, fun h => h.2 .posterior later_amendment⟩

/-- The reading not taken: čl. 312 does not bind the legislator of 73/05. -/
def judgeDecidesNoClause : Norm Procedure Decider := { judgeDecides with overrides := fun _ => False }

/-- On that reading the later paragraph of the ZVP prevails and the collision is no defect. -/
theorem settled_if_clause_not_prospective : Settled associateMay judgeDecidesNoClause := by
  refine ⟨⟨.posterior, rfl, later_amendment⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_special.2 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih3682
