import BihLaw.Patterns.Numeric

/-!
# BIH-1685, cross-check (MH-1509)

Second formalization, written without reading `BihLaw.Findings.Bih1685` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1509 and the text in
`corpus/state/zakon-o-osnovama-sigurnosti-saobracaja-na-putevima-u-bosni-i-hercegovini/`.

**The text.**

* Čl. 118: "Na autoput se ne smije uključiti motorno vozilo koje vuče drugo motorno vozilo koje se zbog neispravnosti ne može
  kretati."
* Čl. 122: "Odredbe čl. od 116. do 121. ovog Zakona primjenjuju se i na saobraćaj na putu rezerviranom za saobraćaj motornih vozila
  i brzom putu."
* Čl. 236 st. 1 (50 to 250 KM) tač. 17: "vozač motornog vozila koje vuče drugo motorno vozilo ako postupi protivno odredbama člana
  118. stav (1) i člana 122.;"
* Čl. 238 st. 1 (40 KM) tač. 32: "vozač motornog vozila koji na putu rezerviranom za saobraćaj motornih vozila postupi protivno
  odredbama člana 117. st. (1) i (3) i člana 118. stav (1) i čl. 120. i 122.;"

**Reading.**

* The lists of articles are read distributively: breaking one of the listed prohibitions is the offence. No driver can break čl. 117
  st. 1, 117 st. 3, 118 and 120 in one act, and čl. 122 holds no prohibition of its own; it carries the others to two more roads.
  So tač. 17 covers the motorway (čl. 118) and the reserved road and the 'brzi put' (čl. 118 with 122).
* The three roads are three categories: each is marked by its own sign (čl. 9 st. 1 tač. 2, 8, 11).
* Čl. 236 st. 2 and čl. 238 st. 2 set other fines when an accident (in čl. 236 also an immediate danger) follows. They are
  exceptions to st. 1.
* *Lex specialis*: tač. 17 is special by the conduct (towing only), tač. 32 by the road (reserved only). Each names the disputed case
  itself, tač. 17 by citing čl. 122 and tač. 32 by citing čl. 118, so neither is a general rule the other narrows. Both were in
  the original text (6/06) in these words; no amendment made one of them the later rule.
-/

namespace BihLaw.Findings.Bih1685CrossCheck

open BihLaw BihLaw.Patterns

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26"
    article }

inductive Road where
  | autoput | rezerviran | brziPut | ostali
  deriving DecidableEq, Repr

/-- What the driver does, as far as čl. 117, 118 and 120 forbid it. -/
inductive Act where
  /-- čl. 117 st. 1: stops outside the marked surfaces off the carriageway -/
  | zaustavljanje
  /-- čl. 117 st. 3: makes a U-turn or reverses -/
  | okretanjeIliUnazad
  /-- čl. 118: joins the road's traffic -/
  | ukljucivanje
  /-- čl. 120: a lorry over 7.500 kg or a combination over 7 m uses a lane other than the two rightmost of three or more -/
  | zabranjenaTraka
  /-- none of these -/
  | drugo
  deriving DecidableEq, Repr

structure Situation where
  road : Road
  act : Act
  /-- 'vozač motornog vozila' -/
  motorVehicle : Bool
  /-- the vehicle tows another motor vehicle -/
  tows : Bool
  /-- the towed one 'se zbog neispravnosti ne može kretati' -/
  towedBrokenDown : Bool
  immediateDanger : Bool
  accident : Bool
  deriving DecidableEq, Repr

/-- The roads čl. 116 to 121 govern: the motorway, and by čl. 122 the reserved road and the 'brzi put'. -/
def Governed (r : Road) : Prop := r = .autoput ∨ r = .rezerviran ∨ r = .brziPut

/-- A breach of čl. 118, alone or with čl. 122. -/
def Breach118 (s : Situation) : Prop :=
  Governed s.road ∧ s.act = .ukljucivanje ∧ s.motorVehicle = true ∧ s.tows = true ∧ s.towedBrokenDown = true

/-- Čl. 236 st. 1 tač. 17. Conditions: driver of a motor vehicle that tows another; breach of čl. 118 on a road it governs.
Exception: st. 2. Content: a fine from 50 to 250 KM. -/
def item17 : Norm Situation (Qty .fening) where
  source := src "čl. 236 st. 1 tač. 17"
  scope s := s.motorVehicle = true ∧ s.tows = true ∧ Breach118 s
  exceptions := [⟨src "čl. 236 st. 2", fun s => s.immediateDanger = true ∨ s.accident = true⟩]
  deontic := within (fun _ => km 50) (fun _ => km 250)

/-- Čl. 238 st. 1 tač. 32. Conditions: driver of a motor vehicle; on a reserved road; breach of čl. 117 st. 1 or 3, 118 or 120.
Exception: st. 2. Content: a fine of 40 KM. -/
def item32 : Norm Situation (Qty .fening) where
  source := src "čl. 238 st. 1 tač. 32"
  scope s := s.motorVehicle = true ∧ s.road = .rezerviran ∧
    (s.act = .zaustavljanje ∨ s.act = .okretanjeIliUnazad ∨ Breach118 s ∨ s.act = .zabranjenaTraka)
  exceptions := [⟨src "čl. 238 st. 2", fun s => s.accident = true⟩]
  deontic := exactly fun _ => km 40

/-- A driver joins a reserved road while towing a car that broke down; no danger and no accident follow. -/
def witness : Situation := ⟨.rezerviran, .ukljucivanje, true, true, true, false, false⟩

theorem collide : Collide item17 item32 witness := by
  refine ⟨⟨⟨rfl, rfl, Or.inr (Or.inl rfl), rfl, rfl, rfl, rfl⟩, ?_⟩,
    ⟨⟨rfl, rfl, Or.inr (Or.inr (Or.inl ⟨Or.inr (Or.inl rfl), rfl, rfl, rfl, rfl⟩))⟩, ?_⟩, ?_⟩
  · simp [item17, witness]
  · simp [item32, witness]
  · rintro c ⟨⟨h, _⟩, e⟩
    have e : c = km 40 := e
    subst e
    exact absurd h (by decide)

/-- Neither is narrower: joining a motorway while towing is only under tač. 17, stopping on a reserved road only under tač. 32. -/
theorem unsettled : ¬ Settled item17 item32 ∧ ¬ Settled item32 item17 :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.autoput, .ukljucivanje, true, true, true, false, false⟩)
      ⟨rfl, rfl, Or.inl rfl, rfl, rfl, rfl, rfl⟩ (fun h => nomatch h.2.1))
    (not_moreSpecific_of (t := ⟨.rezerviran, .zaustavljanje, true, false, false, false, false⟩)
      ⟨rfl, rfl, Or.inl rfl⟩ (fun h => nomatch h.2.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The driver of a motor vehicle who joins a reserved road while towing a broken-down car, without danger or accident, is under both
items: tač. 17 through čl. 118 and 122, tač. 32 through čl. 118. The fine is at least 50 KM by one and exactly 40 KM by the other. -/
theorem conflict : GenuineConflict item17 item32 := ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih1685CrossCheck
