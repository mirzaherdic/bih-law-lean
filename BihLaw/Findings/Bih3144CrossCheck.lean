import BihLaw.Defeasible

/-!
# BIH-3144, second formalization (MH-2386)

Written from the claim and the articles alone. Zakon o državljanstvu Republike Srpske čl. 3 has the authorities of
Republika Srpska treat a dual citizen only as a citizen of Republika Srpska; the treaties with Croatia (čl. 3) and with
the Federal Republic of Yugoslavia (čl. 5, now applied with Serbia) have a dual citizen who is in the other state
treated as a citizen of that state.
-/

namespace BihLaw.Findings.Bih3144CrossCheck

inductive State where
  | bih
  | croatia
  | serbia
  | other
  deriving Repr, DecidableEq

/-- The matter decided, as far as the treaties provide otherwise for it. -/
inductive Matter where
  | ordinary
  /-- Military or other compulsory service (Croatia čl. 5, Yugoslavia čl. 7). -/
  | service
  /-- Voting rights (Croatia čl. 6, Yugoslavia čl. 9). -/
  | voting
  /-- A dual citizen posted to a mission or consulate of one party in the other (Croatia čl. 7 st. 3, Yugoslavia čl. 10
  st. 3). -/
  | posting
  /-- Taxes and other financial obligations (Yugoslavia čl. 8). -/
  | tax
  deriving Repr, DecidableEq

structure Situation where
  /-- Citizen of Republika Srpska, and so of BiH (RS law čl. 2 st. 1). -/
  rsCitizen : Bool
  /-- The other citizenship. -/
  foreign : Option State
  /-- Where the person is when the matter is decided. -/
  located : State
  /-- The proceedings are before an authority of Republika Srpska; otherwise before one of the state `located`. -/
  beforeRS : Bool
  matter : Matter
  deriving Repr, DecidableEq

/-- As whose citizen the authority treats the person. -/
structure Treatment where
  /-- As a citizen of Republika Srpska and so of BiH. -/
  asDomestic : Bool
  /-- As a citizen of the other state. -/
  asForeign : Bool
  deriving Repr, DecidableEq

/-- RS law čl. 3: "Državljanin Republike Srpske koji ima i strano državljanstvo u postupku pred organima vlasti Republike
Srpske smatra se isključivo državljaninom Republike Srpske." No proviso for treaties. -/
def onlyRS : Norm Situation Treatment :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
                gazette := "Službeni glasnik Republike Srpske 59/14", article := "čl. 3" }
    enacted := 20140719
    scope := fun s => s.rsCitizen = true ∧ (∃ f, s.foreign = some f ∧ f ≠ .bih) ∧ s.beforeRS = true
    deontic := .duty fun _ c => c.asDomestic = true ∧ c.asForeign = false }

def croatiaSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Ugovor između Bosne i Hercegovine i Republike Hrvatske o dvojnom državljanstvu"
    gazette := "Službeni glasnik BiH – Međunarodni ugovori 10/11", article := article }

def yugoslaviaSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Ugovor o dvojnom državljanstvu između Bosne i Hercegovine i Savezne Republike Jugoslavije"
    gazette := "Službeni glasnik BiH – Međunarodni ugovori 4/03", article := article }

/-- Treaty with Croatia čl. 3: "Dvojni državljanin kada se nalazi na državnom području Bosne i Hercegovine, odnosno
Republike Hrvatske smatra se isključivo državljaninom one ugovorne strane na čijem se državnom području nalazi, ukoliko
ovim Ugovorom nije drugačije određeno." Dual citizens are the citizens of both parties (čl. 1). The article names no
authority and is not limited to that of the place. The matters for which the treaty provides otherwise are its
exceptions. -/
def croatia : Norm Situation Treatment :=
  { source := croatiaSource "čl. 3"
    scope := fun s => s.rsCitizen = true ∧ s.foreign = some .croatia ∧ (s.located = .bih ∨ s.located = .croatia)
    exceptions :=
      [{ source := croatiaSource "čl. 5", holds := fun s => s.matter = .service },
       { source := croatiaSource "čl. 6", holds := fun s => s.matter = .voting },
       { source := croatiaSource "čl. 7 st. 3", holds := fun s => s.matter = .posting }]
    deontic := .duty fun s c =>
      (s.located = .bih → c.asDomestic = true ∧ c.asForeign = false) ∧
      (s.located = .croatia → c.asForeign = true ∧ c.asDomestic = false) }

/-- Treaty with Yugoslavia čl. 5: "Dvojni državljanin, kada se nalazi na teritoriji Bosne i Hercegovine smatra se
državljaninom Bosne i Hercegovine, odnosno kada se nalazi na teritoriji Savezne Republike Jugoslavije smatra se
jugoslovenskim državljaninom." Without 'isključivo', so only the named citizenship is required here. -/
def yugoslavia : Norm Situation Treatment :=
  { source := yugoslaviaSource "čl. 5"
    scope := fun s => s.rsCitizen = true ∧ s.foreign = some .serbia ∧ (s.located = .bih ∨ s.located = .serbia)
    exceptions :=
      [{ source := yugoslaviaSource "čl. 7", holds := fun s => s.matter = .service },
       { source := yugoslaviaSource "čl. 8", holds := fun s => s.matter = .tax },
       { source := yugoslaviaSource "čl. 9", holds := fun s => s.matter = .voting },
       { source := yugoslaviaSource "čl. 10 st. 3", holds := fun s => s.matter = .posting }]
    deontic := .duty fun s c =>
      (s.located = .bih → c.asDomestic = true) ∧ (s.located = .serbia → c.asForeign = true) }

/-- A citizen of Republika Srpska and Croatia who is in Croatia while an authority of Republika Srpska decides on an
ordinary matter. -/
def inCroatia : Situation :=
  { rsCitizen := true, foreign := some .croatia, located := .croatia, beforeRS := true, matter := .ordinary }

/-- The same with Serbia. -/
def inSerbia : Situation := { inCroatia with foreign := some .serbia, located := .serbia }

/-- **BIH-3144, Croatia.** The authority of Republika Srpska must treat the witness only as a citizen of Republika Srpska
(čl. 3 of the law) and only as a citizen of Croatia (čl. 3 of the treaty). Two legal orders and no clause that gives way:
nothing settles it. -/
theorem conflict : GenuineConflict onlyRS croatia := by
  refine ⟨inCroatia, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨.croatia, rfl, by decide⟩, rfl⟩,
    ⟨⟨rfl, rfl, Or.inr rfl⟩, by simp [croatia, inCroatia]⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c h
  have h1 : c.asForeign = false := h.1.2
  have h2 : c.asForeign = true := (h.2.2 rfl).1
  rw [h1] at h2
  cases h2

/-- **BIH-3144, Serbia.** Also without 'isključivo' in the treaty: the law excludes the treatment as a citizen of the
other state that čl. 5 requires. -/
theorem conflict_serbia : GenuineConflict onlyRS yugoslavia := by
  refine ⟨inSerbia, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨.serbia, rfl, by decide⟩, rfl⟩,
    ⟨⟨rfl, rfl, Or.inr rfl⟩, by simp [yugoslavia, inSerbia, inCroatia]⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c h
  have h1 : c.asForeign = false := h.1.2
  have h2 : c.asForeign = true := h.2.2 rfl
  rw [h1] at h2
  cases h2

/-- Control: for a person in Bosnia and Herzegovina the law and the treaty with Croatia say the same. -/
theorem no_collision_in_bih (s : Situation) (h : s.located = .bih) : ¬ Collide onlyRS croatia s := by
  intro hc
  exact hc.2.2 ⟨true, false⟩ ⟨⟨rfl, rfl⟩, fun _ => ⟨rfl, rfl⟩, fun h' => by rw [h] at h'; cases h'⟩

/-! ## The other reading: each state only for its own authorities

Čl. 3 and 5 can be read as the rule that each state treats the dual citizen on its territory as its own, addressed to the
authorities of that territory. The articles do not say so. -/

/-- The norm limited to proceedings before the authorities of the place where the person is. An authority of Republika
Srpska is one of the place only for a person in Bosnia and Herzegovina. -/
def territorial (n : Norm Situation Treatment) : Norm Situation Treatment :=
  { n with scope := fun s => n.scope s ∧ (s.beforeRS = true → s.located = .bih) }

/-- Control: on that reading nothing collides with the treaty with Croatia. -/
theorem no_conflict_if_territorial : ¬ GenuineConflict onlyRS (territorial croatia) := by
  intro ⟨s, h, _⟩
  have hl : s.located = .bih := h.2.1.1.2 h.1.1.2.2
  exact h.2.2 ⟨true, false⟩ ⟨⟨rfl, rfl⟩, fun _ => ⟨rfl, rfl⟩, fun h' => by rw [hl] at h'; cases h'⟩

/-- Control: nor with the treaty with Yugoslavia. -/
theorem no_conflict_if_territorial_serbia : ¬ GenuineConflict onlyRS (territorial yugoslavia) := by
  intro ⟨s, h, _⟩
  have hl : s.located = .bih := h.2.1.1.2 h.1.1.2.2
  exact h.2.2 ⟨true, false⟩ ⟨⟨rfl, rfl⟩, fun _ => rfl, fun h' => by rw [hl] at h'; cases h'⟩

end BihLaw.Findings.Bih3144CrossCheck
