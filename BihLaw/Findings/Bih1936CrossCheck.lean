import BihLaw.Defeasible

/-!
# BIH-1936, cross-check (MH-1747)

Second formalization, written without reading `BihLaw.Findings.Bih1936` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1747 and the text in `corpus/`.

**The law** (Zakon o državljanstvu Federacije BiH, 34/16). Čl. 5 st. 1: "Dijete rođeno nakon stupanja na snagu Ustava Bosne i
Hercegovine stiče državljanstvo Federacije porijeklom: … f) ako je jedan od roditelja djeteta u vrijeme rođenja dijeteta imao
državljanstvo Federacije, a drugi roditelj imao državljanstvo Republike Srpske, dijete stiče državljanstvo Federacije ako je
rođeno na teritoriji Federacije." No consent and no registering parent: those are conditions of tač. e, for a child born
abroad. Čl. 39 st. 1: citizenship "upisuje se u matičnu knjigu rođenih bez donošenja posebnog rješenja kada se utvrdi da lice
ispunjava uvjete za sticanje državljanstva Federacije prema čl. 5., 6. i 7. ovog zakona, kada se upis vrši u okviru osnovnog upisa".

**The rulebook** (85/16, issued under čl. 48 st. 1 of the law). Čl. 15 st. 1: the party "dužan je uz prijavu odnosno zahtjev
priložiti i to: … f) za lica iz člana 5. stav (1) tačka f) Zakona: Obrazac broj 1 ili Obrazac broj 2 … ili izvod iz matične
knjige rođenih za dijete da je rođeno u Federaciji, uvjerenje o državljanstvu Federacije za jednog roditelja, a za drugog
roditelja uvjerenje o državljanstvu Republike Srpske u vrijeme rođenja djeteta. Pored navedenih dokaza, za dijete je potrebno
priložiti i sljedeće: ovjerenu izjavu oba roditelja da su saglasni da dijete stekne državljanstvo Federacije, a ako nisu
saglasni, potreban je dokaz da je roditelj koji je upisao dijete u matičnu knjigu u to vrijeme imao državljanstvo Federacije".
Čl. 42 st. 1: the entry is made when the registrar "na osnovu dokaza iz člana 15. stav (1) … utvrdi da su ispunjeni uvjeti";
čl. 44 st. 1: for persons who do not meet them "prema dokazima iz člana 15. stav (1)" the service "donosi rješenje kojim se odbija
prijava (zahtjev) stranke".

**Priority.** A law and a bylaw made under it; neither has a clause giving way to the other.
-/

namespace BihLaw.Findings.Bih1936CrossCheck

open BihLaw

/-- An application to enter the Federation's citizenship of a child in the register of births. -/
structure Situation where
  /-- born after the Constitution of BiH entered into force (law čl. 5 st. 1) -/
  bornAfterConstitution : Bool
  /-- born in the territory of the Federation -/
  bornInFederation : Bool
  /-- at the birth one parent had the Federation's citizenship -/
  oneParentFederation : Bool
  /-- at the birth the other parent had the citizenship of Republika Srpska -/
  otherParentSrpska : Bool
  /-- the birth and both parents' citizenships are proved by the form and the certificates (first sentence of tač. f) -/
  birthAndCitizenshipsProved : Bool
  /-- the entry is made within the basic entry of the birth (law čl. 39 st. 1, rulebook čl. 42 st. 2 and 3) -/
  basicEntry : Bool
  /-- the rulebook applies to the application (in force since 29. 10. 2016, čl. 84 and 86) -/
  underRulebook : Bool
  /-- a certified statement of both parents that they agree is attached -/
  bothParentsConsent : Bool
  /-- the parent who had the child entered had the Federation's citizenship then, and this is proved -/
  registeringParentFederation : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | enter
  | refuse
  deriving DecidableEq, Repr

/-- The conditions of čl. 5 st. 1 tač. f, all of them. -/
def LawConditions (s : Situation) : Prop :=
  s.bornAfterConstitution = true ∧ s.bornInFederation = true ∧ s.oneParentFederation = true ∧ s.otherParentSrpska = true

/-- What čl. 15 st. 1 tač. f of the rulebook asks for besides the proof of those conditions. -/
def ExtraEvidence (s : Situation) : Prop :=
  s.bothParentsConsent = true ∨ s.registeringParentFederation = true

/-- Law čl. 39 st. 1 with čl. 5 st. 1 tač. f: once it is established that the child meets the conditions, the citizenship is
entered. -/
def law : Duty Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 34/16"
      article := "čl. 5 st. 1 tač. f; čl. 39 st. 1" }
  applies s := LawConditions s ∧ s.birthAndCitizenshipsProved = true ∧ s.basicEntry = true
  compliant _ c := c = .enter

/-- Rulebook čl. 15 st. 1 tač. f with čl. 42 st. 1 and čl. 44 st. 1: entered on the full evidence of tač. f, refused without it. -/
def rulebook : Duty Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana"
      gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25"
      article := "čl. 15 st. 1 tač. f; čl. 42 st. 1; čl. 44 st. 1" }
  applies s := LawConditions s ∧ s.basicEntry = true ∧ s.underRulebook = true
  compliant s c := (c = .enter ↔ s.birthAndCitizenshipsProved = true ∧ ExtraEvidence s)

def lawNorm : Norm Situation Conduct := { law.toNorm with enacted := 20160505 }
def rulebookNorm : Norm Situation Conduct := { rulebook.toNorm with enacted := 20161029 }

def witness : Situation :=
  { bornAfterConstitution := true, bornInFederation := true, oneParentFederation := true, otherParentSrpska := true
    birthAndCitizenshipsProved := true, basicEntry := true, underRulebook := true, bothParentsConsent := false
    registeringParentFederation := false }

/-- A child is born in 2024 in a hospital in Zenica. The mother has the citizenship of Republika Srpska, the father the
Federation's; both facts and the birth are proved. The mother has the child entered; the father and she do not agree on the
child's entity citizenship. The law gives the child the Federation's citizenship and has it entered; the rulebook has the
application refused. -/
theorem conflict : GenuineConflict rulebookNorm lawNorm := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl
      (by simp [rulebookNorm, Duty.toNorm, rulebook, witness, LawConditions])
  · exact Norm.applies_of_no_exceptions rfl (by simp [lawNorm, Duty.toNorm, law, witness, LawConditions])
  · intro c ⟨hr, hl⟩
    have h := (hr.1 hl).2
    simp [ExtraEvidence, witness] at h

/-- The law, being higher, is the norm to apply there. -/
theorem law_prevails : PrevailsBy .superior lawNorm rulebookNorm :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- Control: with the parents' consent, or where the parent from the Federation had the child entered, nothing collides. -/
theorem no_collision_with_evidence (s : Situation) (h : ExtraEvidence s) : ¬ Collide rulebookNorm lawNorm s := by
  intro ⟨_, hl, hc⟩
  exact hc .enter ⟨⟨fun _ => ⟨hl.1.2.1, h⟩, fun _ => rfl⟩, rfl⟩

end BihLaw.Findings.Bih1936CrossCheck
