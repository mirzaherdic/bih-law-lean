import BihLaw.Defeasible

/-!
# BIH-3854: Holding people found at a crime scene for up to six hours so that they give statements (BiH Zakon o krivičnom postupku čl. 220 st. 1) vs the closed list of grounds for depriving a person of liberty (European Convention čl. 5 st. 1)

Formalized in MH-2588, on the model of BIH-3369 (the same pair in the law of the Federation). This module also holds what BIH-3855 (RS) and BIH-3856 (Brčko) share: the situation, the norm of the Convention, the two open terms and the lemmas.

**The criminal procedure law of BiH** ("ZKP"):
* čl. 220 st. 1: 'Ovlaštena službena osoba ima pravo da osobe zatečene na mjestu učinjenja krivičnog djela zadrži radi prikupljanja izjava ako te osobe mogu dati obavještenja važna za krivični postupak i o tome je dužna obavjestiti Tužitelja.
  Zadržavanje tih osoba na mjestu učinjenja krivičnog djela ne može trajati duže od šest sati.'
* čl. 219 st. 2: 'Osoba ne mora dati nikakvu izjavu ni odgovarati na pitanja koja joj ovlaštena službena osoba postavlja, osim davanja osobnih podataka'.
* čl. 81 st. 2, 5 and 7: only the prosecutor or the court summons a witness, and only a witness so summoned must come and testify.

**The Convention** (Bosnian translation of the Council of Europe), čl. 5 st. 1: 'Niko ne smije biti lišen slobode izuzev u niže navedenim slučajevima i u skladu sa zakonom propisanim postupkom', then points a to f. Point a: 'zakonitog lišenja slobode po
presudi nadležnog suda'. Point b: 'zakonitog hapšenja ili lišenja slobode zbog nepovinovanja zakonitom nalogu suda ili u cilju osiguranja izvršenja bilo koje obaveze propisane zakonom'.

**Open term** 'lišen slobode' (`deprived`): the text gives no measure for when a holding takes liberty away and when it only restricts movement. The theorem supposes that the court finds it so. The sources on this and on point b are in BIH-3369.

**Point b** (open term `stayingIsDuty`). The law frees the person from giving the police any statement and states a right of the officer, not a duty of the person. Whether the right to hold is all the same a duty to stay which point b lets the state enforce is
for a court to say. The theorem supposes that it is not; if it is, nothing collides (`no_collision_if_staying_is_duty`).

**Priority.** Constitution of BiH čl. II st. 2: the rights of the Convention 'se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima' (`outranks`). The state law and the Convention belong to one legal order and have
one `rank`, so *posterior* must be read too: the ZKP is in force since 1. 3. 2003 (čl. 451), the Convention binds BiH since 12. 7. 2002 (general knowledge, not read in `corpus/`; any day before 1. 3. 2003 gives the same result). It points to the ZKP, the
Constitution's clause to the Convention: neither is settled (`unsettled`). That clause names the norm to apply and does not cure the law.
-/

namespace BihLaw.Findings.Bih3854

/-! ## Shared with BIH-3855 and BIH-3856 -/

/-- A person whom an officer is considering to hold, or who is held elsewhere. -/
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
  /-- the person serves a prison sentence (point a): a deprivation of liberty by the Convention's own words -/
  servesSentence : Bool
  /-- point c, d, e or f is met: a reasonable suspicion or the prevention of an offence, a minor's supervision, disease or mental illness, expulsion -/
  otherGround : Bool
  deriving Repr

/-- Whether the person is held. -/
abbrev Holds := Bool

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
    why := "the criminal procedure law gives the officer a right and names no duty of the person; the Convention does not say whether such a right is enough" }

/-- The power to hold, in the words the three laws share. Conditions: found at the scene and held there, able to give information that matters, for statements, at most six hours. The officer may hold the person. -/
def mayHold (source : Source) (enacted : Nat) : Norm Holding Holds :=
  { source, enacted
    scope := fun s => s.foundAtScene = true ∧ s.hasInformation = true ∧ s.forStatements = true ∧ s.hours ≤ 6
    deontic := .permission fun _ c => c = true }

/-- Convention čl. 5 st. 1 (quoted above). Condition: a deprivation of liberty; serving a sentence is one by the words of point a. Exceptions: its points. Compliant: the person is not held. -/
def liberty : Norm Holding Holds :=
  { source := conventionSource "čl. 5 st. 1"
    enacted := 20020712
    scope := fun s => deprived.Holds s ∨ s.servesSentence = true
    exceptions := [{ source := conventionSource "čl. 5 st. 1 tač. b", holds := fun s => s.dutyUnfulfilled = true ∨ stayingIsDuty.Holds s },
      { source := conventionSource "čl. 5 st. 1 tač. a, c–f", holds := fun s => s.servesSentence = true ∨ s.otherGround = true }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = false }

/-- Held at the scene for five hours for a statement; personal data given, no other ground. -/
def witness : Holding := ⟨true, true, true, 5, false, false, false⟩

/-- Someone in prison after a judgment: under čl. 5, not under the criminal procedure law's power. -/
def prisoner : Holding := ⟨false, false, false, 5, false, true, false⟩

theorem liberty_applies (h : Determined [deprived] witness) (hb : ¬ stayingIsDuty.Holds witness) : liberty.applies witness := by
  refine ⟨Or.inl (h _ (List.mem_singleton.2 rfl)), ?_⟩
  intro e he
  rcases List.mem_cons.1 he with h | h
  · subst h; exact fun h => h.elim (fun h => Bool.noConfusion h) hb
  · cases List.mem_singleton.1 h; exact fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)

theorem collision (src : Source) (e : Nat) (h : Determined [deprived] witness) (hb : ¬ stayingIsDuty.Holds witness) : Collide (mayHold src e) liberty witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, (by decide : 5 ≤ 6)⟩, liberty_applies h hb, true, rfl, fun h => Bool.noConfusion h⟩

/-! ### Controls, for each of the three laws -/

/-- If staying at the scene is itself a duty under point b, nothing collides. -/
theorem no_collision_if_staying_is_duty (src : Source) (e : Nat) (s : Holding) (hb : stayingIsDuty.Holds s) : ¬ Collide (mayHold src e) liberty s :=
  fun h => h.2.1.2 _ (List.mem_cons.2 (Or.inl rfl)) (Or.inr hb)

/-- A person who has not given their personal data, or is suspected, may be held under both norms. -/
theorem no_collision_if_ground (src : Source) (e : Nat) (s : Holding) (h : s.dutyUnfulfilled = true ∨ s.otherGround = true) : ¬ Collide (mayHold src e) liberty s := by
  intro hc
  cases h with
  | inl h => exact hc.2.1.2 _ (List.mem_cons.2 (Or.inl rfl)) (Or.inl h)
  | inr h => exact hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) (Or.inr h)

/-- A holding that is only a restriction of movement falls outside čl. 5. -/
theorem no_collision_if_not_deprived (src : Source) (e : Nat) (s : Holding) (h : ¬ deprived.Holds s) (hp : s.servesSentence = false) : ¬ Collide (mayHold src e) liberty s :=
  fun hc => hc.2.1.1.elim h fun x => Bool.false_ne_true (hp.symm.trans x)

/-! ## BIH-3854 -/

def zkpSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o krivičnom postupku Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18", article }

/-- ZKP čl. 220 st. 1 (quoted above), in force since 1. 3. 2003. -/
def stateMayHold : Norm Holding Holds := mayHold (zkpSource "čl. 220 st. 1") 20030301

/-- The ZKP is the later act, the Convention has the Constitution's priority, and neither is the narrower one that would decide: neither is settled. -/
theorem unsettled : ¬ Settled stateMayHold liberty ∧ ¬ Settled liberty stateMayHold := by
  have h := unsettled_of_outranks (a := liberty) (b := stateMayHold) (show Rank.law ≠ .constitution by decide) (fun h => h) (show (20020712 : Nat) ≤ 20030301 by decide)
    (not_moreSpecific_of (t := prisoner) (Or.inr rfl) (fun h => Bool.noConfusion h.1)) (fun h => h) (fun h => h)
  exact ⟨h.2, h.1⟩

/-- The witness in words: a passer-by saw a robbery that the authorities of BiH prosecute. Nobody suspects them, and they have given their name. The officer keeps them at the scene for five hours, not free to leave, until somebody has time to take
statements. ZKP čl. 220 st. 1 allows it; the passer-by owes the police no statement, so, unless staying is itself such a duty, no point of the Convention's list covers it and the Convention forbids it. -/
theorem conflict (h : Determined [deprived] witness) (hb : ¬ stayingIsDuty.Holds witness) : GenuineConflict stateMayHold liberty :=
  ⟨witness, collision _ _ h hb, unsettled⟩

/-- Control: without the Constitution's clause the later ZKP would point to itself, and nothing but the clause stands against it. -/
theorem posterior_points_to_law : PrevailsBy .posterior stateMayHold liberty :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih3854
