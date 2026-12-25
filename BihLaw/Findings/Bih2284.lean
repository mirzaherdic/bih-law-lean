import BihLaw.Defeasible

/-!
# BIH-2284 (rejected): interpreter in misdemeanour proceedings, at the party's cost (FBiH courts law čl. 10 st. 2) vs free (FBiH Zakon o prekršajima čl. 5 tač. 6)

Formalized in MH-1711. "ZS": Zakon o sudovima u Federaciji Bosne i Hercegovine (38/05, in force 12. 7. 2005; čl. 10 and čl. 80 st. 2 are those of
38/05). "ZP": Zakon o prekršajima (63/14, in force 14. 8. 2014; 19/25 left čl. 5 and 113 as they were).

* ZS čl. 10 st. 2: '… s tim da će se stranci, na njen zahtjev, osigurati prijevod na ročištu ili prijevod odluke suda na jezik kojim se stranka
  služi u postupku i to u krivičnom postupku na trošak suda, a u svim ostalim postupcima na trošak stranke.'
* ZP čl. 5: 'Svako ko je okrivljen da je počinio prekršaj … Takve osobe imaju pravo da: … 6) dobiju besplatnu pomoć prevodioca ako ne razumiju
  jezik koji se upotrebljava u sudu.'
* ZS čl. 80 st. 2: 'U slučaju da je ovaj Zakon u suprotnosti sa drugim zakonima u Federaciji primjenjivat će se ovaj Zakon.'
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The collision** is real (`collision`): misdemeanour proceedings are not 'krivični postupak' in the ZS, which lists criminal and misdemeanour cases
apart (čl. 27 tač. 1 and 3), so they are among 'svim ostalim postupcima'.

**The two clauses** (`docs/method/conflicts.md`, "Two laws that each claim priority"). Both are of one order and rank and say the same thing. The
later one speaks of the 'drugi zakoni' it found in force, the ZS and its clause among them; if the earlier clause withstood it, the later would say
nothing against that law. So between these two laws only ZP čl. 113 st. 2 counts. ZS čl. 80 st. 3 (52/14, in force 3. 7. 2014) added an exception to
the earlier clause before the ZP was passed, and did not enact st. 2 again. The ZP is also the later law, and ZS čl. 10 is not the narrower norm. So the
pair is settled for the ZP: the interpreter is free (`settled_for_misdemeanour_law`, `not_genuine`).

**Controls.** With neither clause the ZP still prevails (`settled_without_clauses`). Only if both clauses stood at full strength against each
other would the conflict be genuine (`genuine_if_clauses_cancel`): the reading not taken.
-/

namespace BihLaw.Findings.Bih2284

inductive Proceedings where
  | criminal
  | misdemeanour
  | other
  deriving DecidableEq, Repr

/-- A party at a hearing before a court of the Federation for whom what is said is interpreted. -/
structure Hearing where
  proceedings : Proceedings
  /-- The party is the one accused ('okrivljen', ZP čl. 3 st. 1 tač. 3, čl. 5). -/
  accused : Bool
  /-- The party asked for the translation ('na njen zahtjev', ZS čl. 10 st. 2). -/
  requested : Bool
  /-- The party does not understand the language used in court (ZP čl. 5 tač. 6). -/
  doesNotUnderstand : Bool
  deriving Repr

/-- Who bears the cost of the interpreter. -/
inductive Payer where
  | court
  | party
  deriving DecidableEq, Repr

def courtsAct : String := "Zakon o sudovima u Federaciji Bosne i Hercegovine"
def misdemeanourAct : String := "Zakon o prekršajima"

/-- ZS čl. 10 st. 2 (quoted above). Condition: the party asked for it. Compliant: at the court's cost in criminal proceedings, at the party's in all
others. ZS čl. 80 st. 2 puts it before other laws of the Federation, but not before the ZP, whose own clause is later. -/
def courtsLaw : Norm Hearing Payer :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := courtsAct,
        gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := "čl. 10 st. 2" }
    enacted := 20050712
    scope := fun s => s.requested = true
    overrides := fun src => src.act ≠ courtsAct ∧ src.act ≠ misdemeanourAct
    deontic := .duty fun s p => (s.proceedings = .criminal → p = .court) ∧ (s.proceedings ≠ .criminal → p = .party) }

/-- ZP čl. 5 tač. 6 (quoted above); čl. 69 st. 7 binds the court to it at the hearing. Conditions: accused of a misdemeanour, does not understand
the language of the court. Compliant: the help is free. ZP čl. 113 st. 2 puts it before other laws of the Federation. -/
def misdemeanourLaw : Norm Hearing Payer :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := misdemeanourAct,
        gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 5 tač. 6" }
    enacted := 20140814
    scope := fun s => s.proceedings = .misdemeanour ∧ s.accused = true ∧ s.doesNotUnderstand = true
    overrides := fun src => src.act ≠ misdemeanourAct
    deontic := .duty fun _ p => p = .court }

/-- A foreign driver before the municipal court for a misdemeanour asks for an interpreter. -/
def witness : Hearing :=
  { proceedings := .misdemeanour, accused := true, requested := true, doesNotUnderstand := true }

/-- The two articles do collide: one puts the cost on the driver, the other leaves the help free. -/
theorem collision : Collide misdemeanourLaw courtsLaw witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro p ⟨h1, h2⟩
  have h3 := h2.2 (by decide)
  rw [h1] at h3
  exact Payer.noConfusion h3

/-- The ZP is the later law. -/
theorem later : PrevailsBy .posterior misdemeanourLaw courtsLaw :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- ZP čl. 113 st. 2 points to the ZP. -/
theorem later_clause : PrevailsBy .express misdemeanourLaw courtsLaw :=
  Or.inr ⟨by show _ ≠ _; decide, rfl, rfl⟩

/-- ZS čl. 10 st. 2 is not the narrower norm: it also governs a claimant in a civil case. -/
theorem courts_law_not_special : ¬ MoreSpecific courtsLaw misdemeanourLaw :=
  not_moreSpecific_of (t := { witness with proceedings := .other }) rfl (fun h => Proceedings.noConfusion h.1)

/-- Whatever a clause of the ZS says, no rule but that clause points to the ZS. -/
theorem only_the_clause (ov : Source → Prop) (ov' : Source → Prop) (hov : ¬ ov misdemeanourLaw.source) (β : Basis) :
    ¬ PrevailsBy β { courtsLaw with overrides := ov } { misdemeanourLaw with overrides := ov' } := by
  intro hp
  cases β with
  | specialis => exact courts_law_not_special hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (show ¬ (20140814 : Nat) < 20050712 by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact hov h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (show ¬ Rank.law.Above .law by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- The later law, with the later clause, prevails: the interpreter is free. -/
theorem settled_for_misdemeanour_law : Settled misdemeanourLaw courtsLaw :=
  ⟨⟨.express, rfl, later_clause⟩, only_the_clause _ _ (fun h => h.2 rfl)⟩

/-- So the collision is no genuine conflict, in this or any other situation. -/
theorem not_genuine : ¬ GenuineConflict misdemeanourLaw courtsLaw :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_for_misdemeanour_law) h

/-- Control: if the two clauses are both left aside, the ZP prevails as the later law. -/
theorem settled_without_clauses :
    Settled { misdemeanourLaw with overrides := fun _ => False } { courtsLaw with overrides := fun _ => False } :=
  ⟨⟨.posterior, rfl, later⟩, only_the_clause _ _ (fun h => h)⟩

/-- The reading not taken: ZS čl. 80 st. 2 at full strength, also against the later clause. -/
def courtsLawFullClause : Norm Hearing Payer := { courtsLaw with overrides := fun src => src.act ≠ courtsAct }

/-- On that reading the clauses point opposite ways and the conflict would be genuine. -/
theorem genuine_if_clauses_cancel : GenuineConflict misdemeanourLaw courtsLawFullClause :=
  ⟨witness, collision,
    fun h => h.2 .express (Or.inr ⟨by show _ ≠ _; decide, rfl, rfl⟩),
    fun h => h.2 .posterior later⟩

end BihLaw.Findings.Bih2284
