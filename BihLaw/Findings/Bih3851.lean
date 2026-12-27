import BihLaw.Defeasible

/-!
# BIH-3851: no compensation for a person whose improper conduct led to the detention (state Zakon o krivičnom postupku čl. 436 st. 3) vs a right to compensation for every unlawful detention (European Convention čl. 5 st. 5)

Formalized in MH-2587, as its twin for the Federation, BIH-3368.

**The criminal procedure law** ("ZKP"), čl. 436:
* st. 1: 'Pravo na naknadu štete pripada: … c) osobi koja je usljed pogreške ili nezakonitog rada organa neosnovano lišena slobode ili je zadržana duže u pritvoru …'
* st. 3: 'Naknada štete ne pripada osobi koja je svojim nedopuštenim postupcima prouzročila lišenje slobode. U slučajevima iz stava 1. tačke a) ovog člana isključeno je pravo na naknadu štete i ako su postojale okolnosti …'
* čl. 433 st. 1 and 2, applied by čl. 436 st. 4: the claim lapses in three years and goes first to the competent ministry of Bosnia and Herzegovina.

**Which detentions does st. 3 mean?** (`Reading`)
* *All of st. 1 and 2* (`.every`), the reading of the theorem: the first sentence has no limit, while the second names 'stav 1. tačka a)' and adds a further bar for that case only. So the first covers tač. c too.
* *Only detentions the authorities did not get wrong* (`.lawfulOnly`): where the authority broke the law, its error and not the conduct 'caused' the detention. Then nothing collides (`no_collision_if_lawful_only`). The text does not say
  so: both can be causes, since without the conduct no detention would have been sought.

**The Convention** (Bosnian translation of the Council of Europe), čl. 5 st. 5: 'Svako ko je bio žrtva hapšenja ili lišavanja slobode protivno odredbama ovog člana ima pravo na obeštećenje.' No exception for the victim's conduct. A breach of
the article and damage are both in `scope` (the Court's conditions, as read for BIH-3368). Where the detention was lawful the Convention gives nothing: `no_collision_if_lawful`.

**Priority.** Law and Convention are both state norms of rank `law`. Constitution of BiH čl. II st. 2: the rights of the Convention 'se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima.'
So *superior* points to the Convention, while the law is later (čl. 451: in force on 1 March 2003) and *posterior* points to it: neither is settled (`unsettled`), and the Convention is the norm to apply by the Constitution
(`convention_superior`), which does not cure the law. The words of st. 3 are dated by the original law; an amendment that wrote them would be later still, with the same result.

**The Covenant on Civil and Political Rights**, čl. 9 st. 5, gives the same right ('Svako lice koje je žrtva hapšenja ili pritvora ima pravo na naknadu štete'), but the Constitution puts only the Convention and its protocols above the laws.
Taken alone it gives way to the later law, whose conditions cross with it (`covenant_alone_settled`). So the finding rests on the Convention only, unlike its twins for the Federation, RS and Brčko.
-/

namespace BihLaw.Findings.Bih3851

/-- A claim for compensation for a detention. -/
structure Claim where
  /-- the person was deprived of liberty by an error or unlawful act of the authorities, contrary to čl. 5 st. 1 to 4 of the Convention -/
  unlawful : Bool
  /-- the person's own improper conduct led to the detention (ZKP čl. 436 st. 3) -/
  ownImproperConduct : Bool
  /-- the detention did damage to the person -/
  damage : Bool
  /-- the claim was made in time and first to the authority named in ZKP čl. 433 st. 2 -/
  properlyClaimed : Bool
  deriving Repr

/-- Whether compensation is granted. -/
abbrev Granted := Bool

/-- Which detentions čl. 436 st. 3, first sentence, means. -/
inductive Reading where
  | every
  | lawfulOnly
  deriving Repr, DecidableEq

def zkpSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o krivičnom postupku Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18", article }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def covenantSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima"
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article := "čl. 9 st. 5" }

/-- ZKP čl. 436 st. 3, first sentence (quoted above). Conditions: a claim, and the person's improper conduct led to the detention; on the narrower reading also a detention without an error of the authorities. Compliant: no compensation. -/
def exclusion (r : Reading) : Norm Claim Granted :=
  { source := zkpSource "čl. 436 st. 3"
    enacted := 20030301
    scope := fun s => s.properlyClaimed = true ∧ s.ownImproperConduct = true ∧ (r = .lawfulOnly → s.unlawful = false)
    deontic := .duty fun _ c => c = false }

/-- The right to compensation (both treaties, quoted above). Conditions: a detention contrary to the treaty, damage, a claim properly made. Compliant: compensation is granted. `inForce` is the day the treaty began to bind BiH. -/
def right (source : Source) (inForce : Nat) (outranks : Source → Prop) : Norm Claim Granted :=
  { source, outranks
    enacted := inForce
    scope := fun s => s.properlyClaimed = true ∧ s.unlawful = true ∧ s.damage = true
    deontic := .duty fun _ c => c = true }

/-- Convention čl. 5 st. 5, with the priority of the Constitution of BiH čl. II st. 2. The corpus does not print the day it began to bind BiH; the result holds for each day before 1 March 2003, and the Constitution applied it from the start. -/
def convention (inForce : Nat) : Norm Claim Granted := right (conventionSource "čl. 5 st. 5") inForce (fun src => src.rank ≠ .constitution)

/-- Covenant čl. 9 st. 5, read with the word 'unlawful' of its English text. -/
def covenant (inForce : Nat) : Norm Claim Granted := right covenantSource inForce (fun _ => False)

/-- Unlawful detention with damage, sought because of the person's own improper conduct; a proper claim. -/
def witness : Claim := ⟨true, true, true, true⟩

theorem exclusion_applies : (exclusion .every).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => Reading.noConfusion h⟩

theorem convention_applies (d : Nat) : (convention d).applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- The rules point opposite ways: *superior* to the Convention, *posterior* to the later law. Neither is settled. -/
theorem unsettled (r : Reading) (d : Nat) (h0 : 0 < d) (hd : d < 20030301) : ¬ Settled (exclusion r) (convention d) ∧ ¬ Settled (convention d) (exclusion r) :=
  ⟨fun h => h.2 .superior ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩,
    fun h => h.2 .posterior ⟨rfl, rfl, by simp [exclusion, convention, right, zkpSource, conventionSource], h0, hd⟩⟩

/-- The witness in words: an accused person threatened a witness, an improper act on any view. For that reason (čl. 132 st. 1 tač. b) the prosecutor asked for detention, and the court ordered it without first hearing the accused, which
čl. 131 st. 2 of the ZKP requires, so the detention was unlawful. It did them damage, and they ask for compensation in time. ZKP čl. 436 st. 3 has it refused, because their conduct led to the detention; the Convention has it granted. -/
theorem conflict (d : Nat) (h0 : 0 < d) (hd : d < 20030301) : GenuineConflict (exclusion .every) (convention d) :=
  ⟨witness, ⟨exclusion_applies, convention_applies d, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩, unsettled .every d h0 hd⟩

/-- The Convention is the higher norm (Constitution čl. II st. 2). That says which norm to apply and does not cure the law. -/
theorem convention_superior (r : Reading) (d : Nat) : PrevailsBy .superior (convention d) (exclusion r) :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩

/-! ## Controls -/

/-- Against the Covenant alone the later law prevails: no clause puts the Covenant above the laws of the state, and neither rule is the narrower. -/
theorem covenant_alone_settled (d : Nat) (h0 : 0 < d) (hd : d < 20030301) : Settled (exclusion .every) (covenant d) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [exclusion, covenant, right, zkpSource, covenantSource], h0, hd⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Bool.noConfusion (h.2.2.1 ⟨true, false, true, true⟩ ⟨rfl, rfl, rfl⟩).2.1
  | posterior => exact Nat.lt_asymm hd h.2.2.2.2
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact Nat.lt_irrefl _ h.2
    · exact Rank.noConfusion h.2.1
    · exact h

/-- If st. 3 leaves out detentions the authorities got wrong, nothing collides. -/
theorem no_collision_if_lawful_only (d : Nat) (s : Claim) : ¬ Collide (exclusion .lawfulOnly) (convention d) s :=
  fun h => Bool.noConfusion ((h.1.1.2.2 rfl).symm.trans h.2.1.1.2.1)

/-- A lawful detention: the Convention gives no right and st. 3 is free to refuse. -/
theorem no_collision_if_lawful (d : Nat) (r : Reading) (s : Claim) (h : s.unlawful = false) : ¬ Collide (exclusion r) (convention d) s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.1)

end BihLaw.Findings.Bih3851
