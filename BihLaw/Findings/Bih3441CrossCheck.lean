import BihLaw.Defeasible

/-!
# BIH-3441, cross-check (MH-2516)

Police of Županija Posavska: candidate and officer up for promotion.

Second formalization, made from the claim and the articles in `corpus/`, without the first module.

The question for the body that decides: may it leave the person out *because of* the criminal proceedings? The cantonal law says
it must, while they run; FBiH Zakon o krivičnom postupku čl. 19 says from which moment such a consequence takes effect.
What else may stand in the person's way is not part of either norm.
-/

namespace BihLaw.Findings.Bih3441CrossCheck

open BihLaw

/-- Whose case the body decides. -/
inductive Uloga where
  /-- a candidate for police officer (čl. 57) -/
  | prijem
  /-- a police officer who applied for a higher rank (čl. 84) -/
  | unapredjenje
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

/-- `iskljucen`: the person is not admitted, recommended or chosen (or is dismissed) because of the criminal proceedings. -/
structure Odluka where
  iskljucen : Bool

/-- Criminal proceedings run against the person. From the confirmed indictment on that is so on every reading (Zakon o krivičnom
postupku čl. 21 tač. b: the person is then 'optuženi'); an investigation is taken in by `policijaOdIstrage` below. -/
def Vodi (s : Slucaj) : Prop := s.faza = .optuznicaPotvrdjena ∨ s.faza = .osudjujucaPresuda

/-- Čl. 57 tač. f: a candidate must meet the condition 'da protiv njega nije pokrenut kazneni postupak ili potvrđena optužnica', and
čl. 56 st. 1 has candidates who do not meet the conditions 'isključe iz procesa odabira'. A confirmed indictment fails both of its
limbs, however 'ili' is read. Čl. 84 st. 1 tač. e: an officer may be promoted 'pod uvjetom … da se protiv njega ne vodi kazneni ili
stegovni postupak za težu povredu službene dužnosti'; one negation covers both kinds of proceedings. The words 'za težu povredu
službene dužnosti' belong to the disciplinary ones: a criminal case is about a criminal offence. Neither item has an exception for
the gravity of the offence. -/
def policija : Norm Slucaj Odluka :=
  { source := { jurisdiction := .canton "Posavski", rank := .law
                act := "Zakon o policijskim službenicima Županije Posavske"
                gazette := "Narodne novine Županije Posavske 17/25"
                article := "čl. 57 tač. f; čl. 84 st. 1 tač. e" }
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
def svjedok (u : Uloga) : Slucaj := ⟨u, .optuznicaPotvrdjena, true, 3, false, false⟩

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

/-- **The conflict.** The witness is a candidate for police officer (čl. 57), with a confirmed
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

/-- The right is one the person already holds: never so here, a post or rank is only applied for. -/
def Stecena (_ : Uloga) : Prop := False

/-- Čl. 19 read as speaking only of rights already held. Its words ('ograničenje određenih prava') have no such limit. -/
def samoStecena : Norm Slucaj Odluka := { zkp with scope := fun s => zkp.scope s ∧ Stecena s.uloga }

theorem no_conflict_if_only_held_rights : ¬ GenuineConflict policija samoStecena :=
  fun ⟨_, hc, _⟩ => hc.2.1.1.2

/-! ## Added in the comparison with the first module: does čl. 19 give the first day?

'Ne vodi' (čl. 84) names the proceedings and no stage or day. Čl. 57 tač. f does name one, 'ili potvrđena optužnica' (below).
Čl. 19 is written for a rule of just this kind and can be read as giving it its first day; then the two laws complete each other. -/

/-- The cantonal norm read together with čl. 19: it waits until the moment of čl. 19 has come. -/
def policijaOdDanaZkp : Norm Slucaj Odluka :=
  { policija with exceptions := [⟨zkpIzvor, fun s => zkp.applies s ∧ ¬ Nastupile s⟩] }

/-- On that reading nothing collides, in any case if both rules are read so; for čl. 57 its own words are against it. -/
theorem no_conflict_if_zkp_sets_the_day : ¬ GenuineConflict policijaOdDanaZkp zkp := by
  intro ⟨s, hc, _⟩
  have h : Nastupile s :=
    Classical.byContradiction fun h => hc.1.2 _ (List.mem_singleton.2 rfl) ⟨hc.2.1, h⟩
  exact hc.2.2 ⟨true⟩ ⟨rfl, fun _ => h⟩

/-- Čl. 57 tač. f alone: a candidate for police officer; proceedings are started, or the indictment is confirmed. -/
def prijemNorma : Norm Slucaj Odluka :=
  { policija with
    source := { policija.source with article := "čl. 57 tač. f" }
    scope := fun s => s.uloga = .prijem ∧ (Vodi s ∨ s.faza = .optuznicaPotvrdjena) }

/-- **The conflict for the candidate alone**, the claim this finding is narrowed to. -/
theorem conflict_entry : GenuineConflict prijemNorma zkp :=
  ⟨svjedok .prijem, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, (collide .prijem).2.1, (collide .prijem).2.2⟩,
    unsettled_of_order_ne (by simp [prijemNorma, policija, zkp, zkpIzvor]) (fun h => h) (fun h => h)⟩

/-- Even if čl. 19 gave the first day to 'nije pokrenut', the words 'ili potvrđena optužnica' bar the candidate before the judgment. -/
theorem conflict_entry_if_zkp_sets_the_day_of_started :
    GenuineConflict { prijemNorma with scope := fun s =>
      s.uloga = .prijem ∧ ((Vodi s ∧ Nastupile s) ∨ s.faza = .optuznicaPotvrdjena) } zkp :=
  ⟨svjedok .prijem, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, (collide .prijem).2.1, (collide .prijem).2.2⟩,
    unsettled_of_order_ne (by simp [prijemNorma, policija, zkp, zkpIzvor]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3441CrossCheck
