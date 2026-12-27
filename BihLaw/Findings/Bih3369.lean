import BihLaw.Defeasible

/-!
# BIH-3369: holding people found at a crime scene for up to six hours so that they give statements (FBiH Zakon o krivičnom postupku čl. 235 st. 1) vs the closed list of grounds for depriving a person of liberty (European Convention čl. 5 st. 1)

Formalized in MH-2371. The result rests on two open terms of the Convention: 'lišen slobode', and whether the officer's right to hold is itself a duty
of the person under point b (a reading in MH-2371, an open term since the cross-check, MH-2489).

**The criminal procedure law** ("ZKP"):
* čl. 235 st. 1: 'Ovlaštena službena osoba ima pravo da osobe zatečene na mjestu učinjenja krivičnog djela zadrži radi prikupljanja izjava ako te osobe mogu dati obavještenja važna za krivični postupak … Zadržavanje tih osoba na mjestu
  učinjenja krivičnog djela ne može trajati duže od šest sati.'
* čl. 234 st. 2: 'Osoba ne mora dati nikakvu izjavu ni odgovarati na pitanja koja joj ovlaštena službena osoba postavlja, osim davanja osobnih podataka'.
* čl. 95 st. 2, 5 and 7: only the prosecutor or the court summons a witness, and only a witness so summoned must come and testify.

**The Convention** (Bosnian translation of the Council of Europe), čl. 5 st. 1: 'Niko ne smije biti lišen slobode izuzev u niže navedenim slučajevima i u skladu sa zakonom propisanim postupkom', then points a to f. Point b: 'zakonitog hapšenja ili lišenja
slobode zbog nepovinovanja zakonitom nalogu suda ili u cilju osiguranja izvršenja bilo koje obaveze propisane zakonom'.

**Open term** 'lišen slobode': whether a holding takes liberty away or only restricts movement depends on its type, duration, effects and manner (Iliya Stefanov v. Bulgaria, 65755/01, 22 May 2008, § 71); a short time does not exclude it
(Guide on Article 5, § 12). The theorem supposes that the court finds it so.

**Point b** (open term `stayingIsDuty`). It needs a specific and concrete duty that the person has not yet fulfilled (Guide §§ 73, 75; Bereza v. Ukraine, 67800/12, §§ 23, 28), and its content is a matter of domestic law (Guide § 74).
* *No duty is left*, which the theorem supposes: ZKP čl. 234 st. 2 frees the person from giving the police any statement, and the personal data were given.
* *Staying is the duty*: the officer's right to hold implies the person's duty to stay until asked. The European Court accepted about five hours in a police station for a witness's statement (Iliya Stefanov, §§ 73–75), but there
  the law obliged witnesses to appear and to remain at the disposal of the authorities (§ 73). ZKP čl. 235 states no duty of the person, and a duty that consists only in being held would let point b cover every holding a law allows.
  Then nothing collides (`no_collision_if_staying_is_duty`).

**Priority.** Constitution of BiH čl. II st. 2: the rights of the Convention 'se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima.' So the Convention is applied
(`convention_prevails`); that names the norm to apply and does not cure the law of the Federation. No date is given: between two legal orders *lex posterior* never applies.
-/

namespace BihLaw.Findings.Bih3369

/-- A holding the officer is considering. -/
structure Holding where
  /-- the person was found at the scene of a crime and is to be held there -/
  foundAtScene : Bool
  /-- the person can give information that matters for the proceedings -/
  hasInformation : Bool
  /-- the holding is meant for collecting statements -/
  forStatements : Bool
  /-- how long it lasts, in hours -/
  hours : Nat
  /-- a legal duty of the person, other than that of staying, is not yet fulfilled (personal data), or a court order was disobeyed -/
  dutyUnfulfilled : Bool
  /-- point a, c, d, e or f is met: a conviction, a reasonable suspicion or the prevention of an offence, a minor's supervision, disease or mental illness, expulsion -/
  otherGround : Bool
  deriving Repr

/-- Whether the officer holds the person. -/
abbrev Holds := Bool

def zkpSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

/-- The holding is a deprivation of liberty. -/
def deprived : OpenTerm Holding :=
  { term := "lišen slobode", source := conventionSource "čl. 5 st. 1"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "it depends on the type, duration, effects and manner of the holding; the text gives no measure" }

/-- The officer's right to hold is itself a duty of the person to stay that point b lets the state enforce. -/
def stayingIsDuty : OpenTerm Holding :=
  { term := "obaveze propisane zakonom", source := conventionSource "čl. 5 st. 1 tač. b"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "ZKP čl. 235 gives the officer a right and names no duty of the person; the Convention does not say whether such a right is enough" }

/-- ZKP čl. 235 st. 1 (quoted above). Conditions: found at the scene and held there, able to give information that matters, for statements, at most six hours. The officer may hold the person. -/
def mayHold : Norm Holding Holds :=
  { source := zkpSource "čl. 235 st. 1"
    scope := fun s => s.foundAtScene = true ∧ s.hasInformation = true ∧ s.forStatements = true ∧ s.hours ≤ 6
    deontic := .permission fun _ c => c = true }

/-- Convention čl. 5 st. 1 (quoted above). Condition: the holding is a deprivation of liberty. Exceptions: its points. Compliant: the person is not held. -/
def liberty : Norm Holding Holds :=
  { source := conventionSource "čl. 5 st. 1"
    scope := fun s => deprived.Holds s
    exceptions := [{ source := conventionSource "čl. 5 st. 1 tač. b", holds := fun s => s.dutyUnfulfilled = true ∨ stayingIsDuty.Holds s },
      { source := conventionSource "čl. 5 st. 1 tač. a, c–f", holds := fun s => s.otherGround = true }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = false }

/-- Held at the scene for five hours for a statement; personal data given, no other ground. -/
def witness : Holding := ⟨true, true, true, 5, false, false⟩

theorem mayHold_applies : mayHold.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩

theorem liberty_applies (h : Determined [deprived] witness) (hb : ¬ stayingIsDuty.Holds witness) : liberty.applies witness := by
  refine ⟨h _ (List.mem_singleton.2 rfl), ?_⟩
  intro e he
  rcases List.mem_cons.1 he with h | h
  · subst h; exact fun h => h.elim (fun h => Bool.noConfusion h) hb
  · cases List.mem_singleton.1 h; exact fun h => Bool.noConfusion h

/-- The witness in words: a passer-by saw a robbery. Nobody suspects them, and they have given their name. The officer keeps them at the scene for five hours, not free to leave, until somebody has time to take statements. ZKP čl. 235
st. 1 allows it; the passer-by owes the police no statement, so, unless staying is itself such a duty, no point of the Convention's list covers it and the Convention forbids it. -/
theorem conflict (h : Determined [deprived] witness) (hb : ¬ stayingIsDuty.Holds witness) : GenuineConflict mayHold liberty := by
  refine ⟨witness, ⟨mayHold_applies, liberty_applies h hb, true, rfl, fun h => Bool.noConfusion h⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The Convention is the norm to apply in the witness situation. -/
theorem convention_prevails (h : Determined [deprived] witness) (hb : ¬ stayingIsDuty.Holds witness) : Prevails liberty mayHold witness := by
  refine ⟨liberty_applies h hb, mayHold_applies, ⟨.superior, Or.inr (Or.inr (fun h => Rank.noConfusion h)), fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-! ## Controls -/

/-- If staying at the scene is itself a duty under point b, nothing collides. -/
theorem no_collision_if_staying_is_duty (s : Holding) (hb : stayingIsDuty.Holds s) : ¬ Collide mayHold liberty s :=
  fun h => h.2.1.2 _ (List.mem_cons.2 (Or.inl rfl)) (Or.inr hb)

/-- A person who has not given their personal data, or is suspected, may be held under both norms. -/
theorem no_collision_if_ground (s : Holding) (h : s.dutyUnfulfilled = true ∨ s.otherGround = true) : ¬ Collide mayHold liberty s := by
  intro hc
  cases h with
  | inl h => exact hc.2.1.2 _ (List.mem_cons.2 (Or.inl rfl)) (Or.inl h)
  | inr h => exact hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) h

/-- A holding that is only a restriction of movement falls outside čl. 5. -/
theorem no_collision_if_not_deprived (s : Holding) (h : ¬ deprived.Holds s) : ¬ Collide mayHold liberty s :=
  fun hc => h hc.2.1.1

end BihLaw.Findings.Bih3369
