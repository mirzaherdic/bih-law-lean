import BihLaw.Defeasible

/-!
# BIH-1570, cross-check (MH-1434)

Whether the FBiH appointments law applies in Zapadnohercegovački kanton: it stops applying there (ŽZH appointments law
čl. 18) against its own čl. 1 st. 2, which applies it at all levels of government, cantons included. Written from the
articles alone, before the first formalization was opened.
-/

namespace BihLaw.Findings.Bih1570CrossCheck

inductive Razina where
  | federacija
  | kanton (ime : String)
  /-- a municipality or city in the named canton -/
  | opcinaIliGrad (kanton : String)
  deriving DecidableEq

/-- The level lies in Zapadnohercegovački kanton, 'uključujući općine i gradove' (cantonal law čl. 1 st. 2). -/
def Razina.uZZH : Razina → Prop
  | .federacija => False
  | .kanton k => k = "Zapadnohercegovački"
  | .opcinaIliGrad k => k = "Zapadnohercegovački"

/-- A final appointment to a position. -/
structure Imenovanje where
  razina : Razina
  /-- FBiH law čl. 2 st. 1 item 1.5 (i): the authority has a legal interest in the body -/
  pravniInteres : Bool
  /-- item 1.5 (ii): the body is covered by, or expressly exempted in, the civil service law -/
  drzavnaSluzbaIliIzuzet : Bool
  /-- item 1.5 (iii): the authority has the lawful right to nominate or appoint to the body -/
  pravoImenovanja : Bool
  /-- length of the appointment in months -/
  mjeseci : Nat
  ponovljivo : Bool
  /-- day of the appointment, YYYYMMDD -/
  dan : Nat

/-- Whether the appointing body applies the FBiH appointments law to the appointment. -/
abbrev Postupanje := Bool

/-- 65/13 entered into force on the eighth day after its publication on 23. 8. 2013. -/
def dan65_13 : Nat := 20130831

/-- ŽZH law čl. 18: 'Danom stupanja na snagu ovog Zakona u Županiji Zapadnohercegovačkoj prestaje se primjenjivati
Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine („Službene novine …“; broj: 12/03
i 34/03).' In force 8. 1. 2013 (čl. 19). It has no condition but place and time: čl. 4 (appointments under six months)
limits this law's own procedure, not čl. 18. `iIzmjene`: whether the named law is also meant as later amended
(65/13). Čl. 17 reads this law with the federal ones 'osim ako ti zakoni … nisu u suprotnosti s odredbama ovog
Zakona': it does not give way to a federal law that contradicts it, so no `yields`. -/
def kantonalni (iIzmjene : Bool) : Norm Imenovanje Postupanje :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law
        act := "Zakon o ministarskim, vladinim i drugim imenovanjima u Županiji Zapadnohercegovačkoj"
        gazette := "Narodne novine Županije Zapadnohercegovačke 21/12, 17/20", article := "čl. 18" }
    enacted := 20130108
    scope := fun s => s.razina.uZZH ∧ 20130108 ≤ s.dan ∧ (iIzmjene = true ∨ s.dan < dan65_13)
    deontic := .duty fun _ primijenjen => primijenjen = false }

/-- FBiH law čl. 1 st. 2: 'Ovaj zakon primjenjuje se na svim nivoima vlasti u Federaciji Bosne i Hercegovine …,
uključujući kantone, općine i gradove.' Its matter: final appointments to regulated bodies (čl. 1 st. 1; čl. 2 st. 1
item 1.5: '(i) … pravni interes', '(ii) nije obuhvaćen Zakonom o državnoj službi', 'i (iii) … zakonito pravo da vrše
nominaciju, odnosno imenovanje'). Čl. 3 st. 2 excepts what čl. 4 exempts; since 65/13 čl. 4 only defines appointments
of at most three months that cannot be repeated: taken here as excepted, the reading that favours no conflict. Čl. 18
gives way to no cantonal act. -/
def federalni : Norm Imenovanje Postupanje :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13", article := "čl. 1 st. 2" }
    enacted := 20030226
    scope := fun s => s.pravniInteres = true ∧ s.drzavnaSluzbaIliIzuzet = false ∧ s.pravoImenovanja = true ∧
      20030226 ≤ s.dan
    exceptions :=
      [{ source :=
          { jurisdiction := .fbih, rank := .law
            act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine"
            gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13", article := "čl. 3 st. 2, čl. 4" }
         holds := fun s => s.mjeseci ≤ 3 ∧ s.ponovljivo = false }]
    deontic := .duty fun _ primijenjen => primijenjen = true }

/-- A four-year appointment to the managing board of a public enterprise of the canton. -/
def odbor (dan : Nat) : Imenovanje :=
  { razina := .kanton "Zapadnohercegovački", pravniInteres := true, drzavnaSluzbaIliIzuzet := false
    pravoImenovanja := true, mjeseci := 48, ponovljivo := true, dan := dan }

theorem federalni_vazi (dan : Nat) (h : 20030226 ≤ dan) : federalni.applies (odbor dan) := by
  refine ⟨⟨rfl, rfl, rfl, h⟩, ?_⟩
  intro e he
  simp only [federalni, List.mem_singleton] at he
  subst he
  simp [odbor]

theorem sukob_na_dan (r : Bool) (dan : Nat) (h : 20130108 ≤ dan) (hr : r = true ∨ dan < dan65_13) :
    GenuineConflict (kantonalni r) federalni := by
  refine ⟨odbor dan, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h, hr⟩, federalni_vazi dan (by omega), ?_⟩, ?_⟩
  · intro c ⟨h1, h2⟩
    have h1' : c = false := h1
    have h2' : c = true := h2
    rw [h1'] at h2'
    cases h2'
  · exact unsettled_of_order_ne (by simp [kantonalni, federalni]) (fun h => h) (fun h => h)

/-- Witness: on 25. 12. 2026 the canton's Government appoints a member of the managing board of a public enterprise for
four years. Čl. 18 forbids it to apply the federal law in the canton; čl. 1 st. 2 of that law applies it to cantons,
the body is a regulated one and no civil service body. Čl. 18 is read as naming the law with its amendments. -/
theorem conflict : GenuineConflict (kantonalni true) federalni :=
  sukob_na_dan true 20261225 (by decide) (Or.inl rfl)

/-- On either reading of the citation '12/03 i 34/03' the two collided between 8. 1. and 31. 8. 2013. -/
theorem conflict_2013 (r : Bool) : GenuineConflict (kantonalni r) federalni :=
  sukob_na_dan r 20130301 (by decide) (Or.inr (by decide))

/-- Control: if čl. 18 ended only the text of 12/03 and 34/03, it says nothing of an appointment since 65/13. -/
theorem bez_sudara_ako_samo_stari_tekst (s : Imenovanje) (h : dan65_13 ≤ s.dan) :
    ¬ Collide (kantonalni false) federalni s := by
  intro hc
  rcases hc.1.1.2.2 with h' | h'
  · cases h'
  · omega

/-- Control: outside the canton čl. 18 governs nothing. -/
theorem bez_sudara_u_drugom_kantonu (s : Imenovanje) (h : s.razina = .kanton "Sarajevo") (r : Bool) :
    ¬ Collide (kantonalni r) federalni s := by
  intro hc
  have h1 := hc.1.1.1
  rw [h] at h1
  exact absurd h1 (by simp [Razina.uZZH])

end BihLaw.Findings.Bih1570CrossCheck
