import BihLaw.Temporal

/-!
# BIH-4262: breach of the Posavina law on officials' property that becomes known after more than three years: proceedings must be started (čl. 22 st. 1) vs may no longer be started (FBiH Zakon o prekršajima čl. 50)

Formalized in MH-3691.

* Cantonal law (10/26) čl. 22 st. 1, headed 'Zastara': 'Postupak za utvrđivanje odgovornosti zbog kršenja ovog Zakona obvezno se pokreće u roku od 30 dana od dana saznanja o slučajevima kršenja ovog Zakona, a najkasnije u roku od
  pet godina od dana kršenja ovog Zakona.' St. 2: acts that are crimes are barred under the criminal code. Čl. 27: the law applies from 1. 1. 2027.
* Čl. 21 st. 1 fines the breaches: tač. a up to 2.500 KM (a late yearly declaration), tač. b to d up to 5.000 KM; st. 2 up to 6.000 KM. Čl. 6 st. 1 and 21 st. 3: the Office starts the misdemeanour proceedings.
* Zakon o prekršajima (ZP) čl. 50: 'Prekršajni postupak ne može se pokrenuti ni voditi za: 1) prekršaje za koje je propisana novčana kazna u iznosu do 3.000,00 KM kad prođu dvije godine …; 2) … u iznosu većem od 3.000,00 KM kad prođu
  tri godine od dana kada je prekršaj izvršen, ako ovim zakonom nije drugačije propisano; 3) prekršaje u oblasti poreza, carina, finansija, rada, zaštite na radu, zaštite okoliša i koncesija kada prođe pet godina'.
  'Ovim zakonom' is the ZP itself. Čl. 52 st. 2 and 3: a procedural act to prosecute interrupts the time, which then starts again and ends in any case after twice as long.
* ZP čl. 113 st. 2 has the ZP applied where other laws in the Federation are contrary to it. Across two legal orders that names the norm to apply and settles nothing (`docs/method/conflicts--fines-and-penalties.md`).

**The reference in čl. 21 st. 3** ('Ured pokreće prekršajni postupak …, u skladu sa Zakonom o prekršajima Federacije Bosne i Hercegovine'). It is not read as taking in čl. 50: the next article sets limitation itself, under its own
heading. This is an inference and no clause. On the other reading the pair is settled (`settled_if_reference_reaches_limitation`), and čl. 22 st. 1 would not be quite empty: the 30 days would stay, and after an interruption its five years could
still end before the federal time (`five_years_keep_a_use`).
-/

namespace BihLaw.Findings.Bih4262

def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

/-- A breach of the cantonal law that has become known to the Office. -/
structure Breach where
  /-- day of the breach: for ZP čl. 50, 52 st. 1 'dan kada je prekršaj izvršen' -/
  committed : Date
  /-- day the Office learned of it -/
  learned : Date
  /-- highest fine laid down for it, in KM -/
  maxFine : Nat
  /-- it is a misdemeanour in a field of ZP čl. 50 tač. 3 -/
  listedField : Bool
  /-- it has the features of a crime (cantonal law čl. 21 st. 4, 22 st. 2) -/
  crime : Bool
  /-- last procedural act to prosecute it, if any (ZP čl. 52 st. 2) -/
  interrupted : Option Date
  deriving Repr

/-- Conduct of the Office: the day it starts misdemeanour proceedings, if it does. -/
abbrev Start := Option Date

def cantonalLaw : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o prijavi i postupku provjere podataka o imovini nositelja javnih funkcija u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 10/26", article := "čl. 22 st. 1" }

def misdemeanourLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 50" }

/-- Last day of the five years of the cantonal law. -/
def cantonalEnd (s : Breach) : Date := addYears s.committed 5

/-- ZP čl. 50 tač. 1 to 3: the period in years. -/
def period (s : Breach) : Nat := if s.listedField then 5 else if s.maxFine ≤ 3000 then 2 else 3

/-- Day `d` is still within the federal time: čl. 50 from the breach or, after an interruption, from that act (čl. 52 st. 2, 3), and never beyond twice the period. -/
def InFederalTime (s : Breach) (d : Date) : Prop :=
  d ≤ addYears (s.interrupted.getD s.committed) (period s) ∧ d ≤ addYears s.committed (2 * period s)

/-- Cantonal law čl. 22 st. 1 (quoted above). Conditions: a breach since the law applies (čl. 27), no crime (st. 2), known before five years have passed. Compliant: proceedings are started within 30 days of knowledge and within the five years. -/
def mustStart : Norm Breach Start :=
  { source := cantonalLaw
    enacted := 20260912
    scope := fun s => 20270101 ≤ s.committed.key ∧ s.crime = false ∧ s.learned ≤ cantonalEnd s
    deontic := .duty fun s c => ∃ d, c = some d ∧ s.learned ≤ d ∧ d ≤ s.learned.addDays 30 ∧ d ≤ cantonalEnd s }

/-- ZP čl. 50 with 52 (quoted above). Condition: a misdemeanour, no crime (ZP čl. 2 st. 1). Compliant: proceedings are not started after the federal time. -/
def mayNotStart : Norm Breach Start :=
  { source := misdemeanourLaw
    enacted := 20140814
    scope := fun s => s.crime = false
    deontic := .duty fun s c => ∀ d, c = some d → InFederalTime s d }

theorem unsettled : ¬ Settled mustStart mayNotStart ∧ ¬ Settled mayNotStart mustStart :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- Every breach that becomes known after the federal time and within the five years is a case of the conflict. -/
theorem conflict_at (s : Breach) (h : mustStart.scope s) (hlate : addYears (s.interrupted.getD s.committed) (period s) < s.learned) :
    GenuineConflictAt mustStart mayNotStart s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h.2.1, ?_⟩, unsettled⟩
  rintro c ⟨⟨d, hd, h1, _, _⟩, hf⟩
  have h2 := (hf d hd).1
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hlate
  omega

/-- No declaration on taking office (čl. 9; fine of 2.000 to 5.000 KM, čl. 21 st. 1 tač. b). -/
def witness : Breach :=
  { committed := ⟨2027, 3, 4⟩, learned := ⟨2030, 9, 10⟩, maxFine := 5000, listedField := false, crime := false, interrupted := none }

/-- The witness in words: an official takes office on 1 February 2027 and, to hide property, files no declaration in the 30 days that end on 3 March. The Office learns of it on 10 September 2030; nothing was done before. Five years have not
passed, so the cantonal law orders proceedings by 10 October 2030. Three years passed on 4 March 2030, so the ZP forbids them. -/
theorem conflict : GenuineConflict mustStart mayNotStart :=
  ⟨witness, conflict_at witness ⟨by decide, rfl, by decide⟩ (by decide)⟩

/-- A late yearly declaration (up to 2.500 KM): the federal time is two years. -/
theorem conflict_yearly : GenuineConflictAt mustStart mayNotStart
    { committed := ⟨2027, 3, 1⟩, learned := ⟨2029, 4, 10⟩, maxFine := 2500, listedField := false, crime := false, interrupted := none } :=
  conflict_at _ ⟨by decide, rfl, by decide⟩ (by decide)

/-! ## Controls -/

/-- The other reading of čl. 21 st. 3: the proceedings are started 'u skladu sa Zakonom o prekršajima' also as to limitation, so čl. 22 st. 1 gives way to the ZP. -/
def mustStartUnderZp : Norm Breach Start := { mustStart with yields := fun src => src.act = "Zakon o prekršajima" }

/-- Then the pair is settled for the ZP. -/
theorem settled_if_reference_reaches_limitation : Settled mayNotStart mustStartUnderZp := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact Jurisdiction.noConfusion h
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- On that reading the five years would still bar something: a breach of March 2027, prosecuted first in January 2030, could under the ZP be taken up in June 2032, which is after the five years. -/
theorem five_years_keep_a_use : ∃ s d, mustStart.scope s ∧ InFederalTime s d ∧ cantonalEnd s < d :=
  ⟨{ witness with learned := ⟨2030, 1, 5⟩, interrupted := some ⟨2030, 1, 10⟩ }, ⟨2032, 6, 1⟩,
    ⟨by decide, rfl, by decide⟩, ⟨by decide, by decide⟩, by decide⟩

/-- Were čl. 22 st. 1 only an outer limit, without the order to start ('obvezno se pokreće'), nothing would collide. -/
def outerLimitOnly : Norm Breach Start := { mustStart with deontic := .duty fun s c => ∀ d, c = some d → d ≤ cantonalEnd s }

theorem no_collision_if_outer_limit_only (s : Breach) : ¬ Collide outerLimitOnly mayNotStart s :=
  fun h => h.2.2 none ⟨fun _ e => Option.noConfusion e, fun _ e => Option.noConfusion e⟩

/-- Nor does anything where the Office learns of the breach within the federal time: it can start the same day. -/
theorem no_collision_in_federal_time (s : Breach) (hv : s.learned.Valid) (h : InFederalTime s s.learned) : ¬ Collide mustStart mayNotStart s := by
  intro hc
  refine hc.2.2 (some s.learned) ⟨⟨_, rfl, Nat.le_refl _, Date.le_addDays hv 30, hc.1.1.2.2⟩, ?_⟩
  intro d e
  cases e
  exact h

/-- So too if the declaring of property were a matter of finance (ZP čl. 50 tač. 3): the two times are then equal. -/
theorem no_collision_if_finance (s : Breach) (hv : s.learned.Valid) (hf : s.listedField = true) (hn : s.interrupted = none) :
    ¬ Collide mustStart mayNotStart s := by
  intro hc
  have h : s.learned.key ≤ (addYears s.committed 5).key := hc.1.1.2.2
  refine no_collision_in_federal_time s hv ⟨?_, ?_⟩ hc <;> rw [Date.le_def] <;> simp only [period, hf, hn, Option.getD_none, if_true, addYears, Date.key] at h ⊢ <;> omega

end BihLaw.Findings.Bih4262
