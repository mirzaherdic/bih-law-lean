import BihLaw.Defeasible

/-!
# BIH-3427, cross-check (MH-2516)

Police of Unsko-sanski kanton: candidate, officer up for promotion, candidate for or member of the police board.

Second formalization, made from the claim and the articles in `corpus/`, without the first module.

The question for the body that decides: may it leave the person out *because of* the criminal proceedings? The cantonal law says
it must, while they run; FBiH Zakon o krivičnom postupku čl. 19 says from which moment such a consequence takes effect.
What else may stand in the person's way is not part of either norm.
-/

namespace BihLaw.Findings.Bih3427CrossCheck

open BihLaw

/-- Whose case the body decides. -/
inductive Uloga where
  /-- a person who applies to become a police officer (čl. 46) -/
  | prijem
  /-- a police officer who applied for a higher rank (čl. 75) -/
  | unapredjenje
  /-- a person proposed for the police board (čl. 125 st. 4) -/
  | izborUOdbor
  /-- a sitting member of the police board whose dismissal the minister has proposed (čl. 125b st. 4) -/
  | clanOdbora
  deriving DecidableEq

/-- How far the criminal case has come. -/
inductive Faza where
  /-- an investigation is open, no indictment is confirmed -/
  | istraga
  /-- the indictment is confirmed, no judgment given -/
  | optuznicaPotvrdjena
  /-- a convicting judgment is given, not yet final -/
  | osudjujucaPresuda
  /-- the case has ended with final effect -/
  | zavrsen
  deriving DecidableEq

structure Slucaj where
  uloga : Uloga
  faza : Faza
  /-- the case is conducted under the Federation's criminal procedure law (čl. 1: the courts of the Federation) -/
  poZkpFbih : Bool
  /-- the highest prison term prescribed for the offence, in years (0: none) -/
  zatvorDo : Nat
  /-- a fine is prescribed as the principal penalty -/
  novcanaGlavna : Bool
  /-- the criminal procedure law itself sets another moment for this consequence ('ako ovim zakonom nije drugačije određeno') -/
  zkpDrugacije : Bool
  /-- suspended or removed from the police for the time being -/
  suspendovan : Bool

/-- `iskljucen`: the person is not admitted, recommended or chosen (or is dismissed) because of the criminal proceedings. -/
structure Odluka where
  iskljucen : Bool

/-- Criminal proceedings run against the person. From the confirmed indictment on that is so on every reading (Zakon o krivičnom
postupku čl. 21 tač. b: the person is then 'optuženi'); an investigation is taken in by `policijaOdIstrage` below. -/
def Vodi (s : Slucaj) : Prop := s.faza = .optuznicaPotvrdjena ∨ s.faza = .osudjujucaPresuda

/-- Čl. 46 tač. f: a person must meet the condition 'da protiv nje nije pokrenut krivični postupak', and čl. 45 st. 1 has candidates
who do not meet the conditions 'isključe iz procesa'. Čl. 75 st. 2 tač. c: the commission recommends only an officer who meets
'sve sljedeće kriterije', among them 'da se protiv njega ne vodi krivični postupak ili disciplinski postupak za tešku povredu
službene dužnosti ili da se ne nalazi pod suspenzijom'. Čl. 125 st. 4 tač. g: a member of the board may be a person 'da se protiv
njega ne vodi krivični postupak'. Čl. 125b st. 4 tač. a: 'Vlada Kantona će na prijedlog ministra razriješiti … člana policijskog
odbora ako: a) prestane ispunjavati neki od uvjeta iz člana 125.' None has an exception for the gravity of the offence. -/
def policija : Norm Slucaj Odluka :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law
                act := "Zakon o policijskim službenicima Unsko-sanskog kantona"
                gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst"
                article := "čl. 46 tač. f; čl. 75 st. 2 tač. c; čl. 125 st. 4 tač. g; čl. 125b st. 4 tač. a" }
    scope := Vodi
    deontic := .duty fun _ c => c.iskljucen = true }

def zkpIzvor : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article := "čl. 19" }

/-- 'krivična djela s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom'. -/
def Laksa (s : Slucaj) : Prop := s.zatvorDo ≤ 5 ∨ s.novcanaGlavna = true

/-- The moment has come: for the lighter offences the convicting judgment, 'bez obzira na to je li postala pravomoćna';
for the others the confirmed indictment. -/
def Nastupile (s : Slucaj) : Prop :=
  s.faza = .osudjujucaPresuda ∨ (s.faza = .optuznicaPotvrdjena ∧ ¬ Laksa s)

/-- Čl. 19: 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava, ove posljedice, ako
ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom kaznom
zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena osuđujuća presuda,
bez obzira na to je li postala pravomoćna.' So the person may be left out because of the proceedings only once the moment has come.
The proviso speaks of 'ovim zakonom' alone: another law, a canton's too, does not come under it, so it is an exception of this
norm and no `yields`. 'Kad je propisano' names no act, so a canton's law is meant too. That losing access to a post is an
'ograničenje određenih prava' is a reading (`samoStecena` below is the other one). -/
def zkp : Norm Slucaj Odluka :=
  { source := zkpIzvor
    scope := fun s => s.poZkpFbih = true ∧ (s.faza = .optuznicaPotvrdjena ∨ s.faza = .osudjujucaPresuda ∨ s.faza = .istraga)
    exceptions := [⟨zkpIzvor, fun s => s.zkpDrugacije = true⟩]
    deontic := .duty fun s c => c.iskljucen = true → Nastupile s }

/-- An indictment for an offence punishable by up to three years is confirmed by a court of the Federation; no judgment yet. -/
def svjedok (u : Uloga) : Slucaj := ⟨u, .optuznicaPotvrdjena, true, 3, false, false, false⟩

theorem collide (u : Uloga) : Collide policija zkp (svjedok u) := by
  refine ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), ⟨⟨rfl, Or.inl rfl⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [zkp, List.mem_singleton] at he
    subst he
    simp [svjedok]
  · intro c ⟨h₁, h₂⟩
    have h := h₂ h₁
    simp [Nastupile, Laksa, svjedok] at h

/-- A canton's law and a law of the Federation: neither *specialis* nor *posterior* reaches across, and no clause gives way. -/
theorem unsettled : ¬ Settled policija zkp ∧ ¬ Settled zkp policija :=
  unsettled_of_order_ne (by simp [policija, zkp, zkpIzvor]) (fun h => h) (fun h => h)

/-- **The conflict.** The witness is a person who applies to become a police officer (čl. 46), with a confirmed
indictment for an offence punishable by up to three years and no judgment. The cantonal law has the person left out because the proceedings run; čl. 19 lets that consequence
begin only on the day of a convicting judgment. -/
theorem conflict : GenuineConflict policija zkp := ⟨svjedok .prijem, collide _, unsettled⟩

/-- The same in every case the cantonal norm covers. -/
theorem conflict_every_case (u : Uloga) : GenuineConflictAt policija zkp (svjedok u) := ⟨collide u, unsettled⟩

/-- The cantonal norm with an open investigation counted as proceedings that run. -/
def policijaOdIstrage : Norm Slucaj Odluka := { policija with scope := fun s => Vodi s ∨ s.faza = .istraga }

/-- The conflict does not depend on when proceedings start. -/
theorem conflict_from_investigation : GenuineConflict policijaOdIstrage zkp := by
  refine ⟨svjedok .prijem, ⟨Norm.applies_of_no_exceptions rfl (Or.inl (Or.inl rfl)), (collide _).2.1,
    (collide .prijem).2.2⟩, ?_⟩
  exact unsettled_of_order_ne (by simp [policijaOdIstrage, policija, zkp, zkpIzvor]) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- For an offence punishable by more than five years, once the indictment is confirmed, both are met by leaving the person out. -/
theorem no_collision_over_five {s : Slucaj} (hf : s.faza = .optuznicaPotvrdjena) (h : 5 < s.zatvorDo)
    (hn : s.novcanaGlavna = false) : ¬ Collide policija zkp s := by
  intro hc
  refine hc.2.2 ⟨true⟩ ⟨rfl, fun _ => Or.inr ⟨hf, ?_⟩⟩
  intro h'
  rcases h' with h' | h'
  · omega
  · rw [hn] at h'
    cases h'

/-- After a convicting judgment nothing collides either, whatever the penalty. -/
theorem no_collision_after_judgment {s : Slucaj} (hf : s.faza = .osudjujucaPresuda) : ¬ Collide policija zkp s :=
  fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => Or.inl hf⟩

/-- The right is one the person already holds. -/
def Stecena (u : Uloga) : Prop := u = .clanOdbora

/-- Čl. 19 read as speaking only of rights already held. Its words ('ograničenje određenih prava') have no such limit. -/
def samoStecena : Norm Slucaj Odluka := { zkp with scope := fun s => zkp.scope s ∧ Stecena s.uloga }

theorem no_collision_if_only_held_rights {s : Slucaj} (h : s.uloga ≠ .clanOdbora) : ¬ Collide policija samoStecena s :=
  fun hc => h hc.2.1.1.2

/-- Even on that reading the dismissal of a sitting member of the board collides. -/
theorem conflict_if_only_held_rights : GenuineConflict policija samoStecena := by
  refine ⟨svjedok .clanOdbora, ⟨(collide _).1, ⟨⟨(collide .clanOdbora).2.1.1, rfl⟩, (collide _).2.1.2⟩, (collide .clanOdbora).2.2⟩, ?_⟩
  exact unsettled_of_order_ne (by simp [samoStecena, policija, zkp, zkpIzvor]) (fun h => h) (fun h => h)

/-! ## 'Ili' between the limbs

Čl. 75 st. 2 tač. c joins its limbs with 'ili' ('… ili da se ne nalazi pod suspenzijom').
Under 'sve sljedeće kriterije' it is read as a list of bars, each of which is enough. Read literally, one limb that is met would
do, and proceedings would bar only an officer in whose case the other limbs fail too. -/

def policijaDoslovno : Norm Slucaj Odluka :=
  { policija with scope := fun s => Vodi s ∧ (s.uloga = .unapredjenje → s.suspendovan = true) }

/-- On the literal reading an officer who fails only the limb on proceedings is not left out. -/
theorem no_collision_if_literal : ¬ Collide policijaDoslovno zkp (svjedok .unapredjenje) := by
  intro hc
  have h := hc.1.1.2 rfl
  simp [svjedok] at h

/-- But the conflict stays for an officer in whose case the other limbs fail too: without the proceedings the item would be met. -/
theorem conflict_if_literal : GenuineConflict policijaDoslovno zkp := by
  refine ⟨{ svjedok .unapredjenje with suspendovan := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, fun _ => by simp⟩, ⟨⟨rfl, Or.inl rfl⟩, ?_⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [zkp, List.mem_singleton] at he
    subst he
    simp [svjedok]
  · intro c ⟨h₁, h₂⟩
    have h := h₂ h₁
    simp [Nastupile, Laksa, svjedok] at h
  · exact unsettled_of_order_ne (by simp [policijaDoslovno, policija, zkp, zkpIzvor]) (fun h => h) (fun h => h)

/-! ## Added in the comparison with the first module: does čl. 19 give the first day?

'Pokrenut' (čl. 46 tač. f) and 'ne vodi' (čl. 75, 125, and through it čl. 125b) name the proceedings and no stage or day.
Čl. 19 is written for a rule of just this kind and can be read as giving it its first day; then the two laws complete each other. -/

/-- The cantonal norm read together with čl. 19: it waits until the moment of čl. 19 has come. -/
def policijaOdDanaZkp : Norm Slucaj Odluka :=
  { policija with exceptions := [⟨zkpIzvor, fun s => zkp.applies s ∧ ¬ Nastupile s⟩] }

/-- On that reading nothing collides, in any case, the dismissal of a member of the board included. -/
theorem no_conflict_if_zkp_sets_the_day : ¬ GenuineConflict policijaOdDanaZkp zkp := by
  intro ⟨s, hc, _⟩
  have h : Nastupile s :=
    Classical.byContradiction fun h => hc.1.2 _ (List.mem_singleton.2 rfl) ⟨hc.2.1, h⟩
  exact hc.2.2 ⟨true⟩ ⟨rfl, fun _ => h⟩

end BihLaw.Findings.Bih3427CrossCheck
