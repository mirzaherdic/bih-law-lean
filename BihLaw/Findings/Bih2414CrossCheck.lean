import BihLaw.Temporal

/-!
# BIH-2414, cross-check (MH-2705)

A second formalization, written from the articles alone.

The collective agreement of the police of Unsko-sanski kanton (13/24) runs for three years (čl. 73
st. 2). After that its rules 'i dalje se primjenjuju, najduže tri mjeseca' (čl. 70). The FBiH Zakon o
radu, under which it is made, says that a collective agreement 'prestaje da važi istekom roka … a
primjenjivaće se najduže 90 dana nakon isteka roka na koji je zaključen' (čl. 140 st. 3). The term ends on
2 April 2027; three months later is 2 July 2027, ninety days later is 1 July 2027. On 2 July the
agreement has its rules applied and the law no longer allows it.

The situation is one day and one rule of the agreement; the conduct is whether the rule is applied to the
employees on that day because of the agreement.
-/

namespace BihLaw.Findings.Bih2414CrossCheck

open BihLaw BihLaw.Temporal

-- `decide` counts ninety days one by one
set_option maxRecDepth 8000

/-! ## Reckoning of time -/

/-- The day three months later: the day of the same number, or the last day of the month if it has no such
day. Zakon o obligacionim odnosima čl. 77 st. 2: 'Rok određen u nedeljama, mesecima ili godinama završava
se onog dana koji se po imenu i broju poklapa sa danom nastanka događaja od koga rok počinje da teče, a
ako takvog dana nema u poslednjem mesecu, kraj roka pada na poslednji dan tog meseca.' -/
def triMjesecaPoslije (d : Date) : Date :=
  let y := if d.month ≤ 9 then d.year else d.year + 1
  let m := if d.month ≤ 9 then d.month + 3 else d.month - 9
  ⟨y, m, min d.day (Date.daysIn y m)⟩

/-- The ninetieth day. Čl. 77 st. 1: 'Rok određen u danima počinje teći prvog dana posle događaja od koga
se rok računa, a završava se istekom poslednjeg dana roka.' -/
def devedesetiDan (d : Date) : Date := d.addDays 90

/-! ## Situations -/

/-- A rule of a collective agreement on one day. -/
structure Situacija where
  /-- the agreement is the one of 13/24 -/
  ovajUgovor : Bool
  /-- it was concluded for a fixed term (Zakon o radu čl. 140 st. 2) -/
  naOdredjenoVrijeme : Bool
  /-- 'pravna pravila kojima se uređuje zaključivanje, obaveze, sadržaj i obim prava' (čl. 70) -/
  praviloCl70 : Bool
  /-- the parties extended it (Zakon o radu čl. 140 st. 4; agreement čl. 73 st. 5) -/
  produzen : Bool
  /-- a new agreement applies in its place (agreement čl. 73 st. 5) -/
  noviUgovor : Bool
  /-- the rule gives the employee a right more favourable than the law's -/
  povoljnijePravo : Bool
  /-- the last day of the term for which it was concluded -/
  krajRoka : Date
  /-- the day looked at -/
  dan : Date

/-- Whether the rule is applied on the day by force of the agreement. -/
inductive Postupanje where
  | primjenjuje
  | nePrimjenjuje
  deriving DecidableEq

/-! ## The norms -/

def cl70 : Source where
  jurisdiction := .canton "Unsko-sanski"
  rank := .bylaw
  act := "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona"
  gazette := "Službeni glasnik Unsko-sanskog kantona 13/24"
  article := "čl. 70, čl. 73 st. 2"

def cl140 : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o radu"
  gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24"
  article := "čl. 140 st. 3 i 4"

/-- Čl. 70: 'Nakon isteka roka na koji je zaključen ovaj Ugovor, u njemu sadržana pravna pravila kojima se
uređuje zaključivanje, obaveze, sadržaj i obim prava i dalje se primjenjuju, najduže tri mjeseca.'

Conditions: this agreement; a rule of the kind named; the term has run out and was not extended. 'I dalje
se primjenjuju' orders the application to go on. 'Najduže' leaves room for an earlier end, which is a new
agreement (čl. 73 st. 5): with one, this norm is taken not to govern. Up to the day three months later the
rule is applied, after it no longer. In force on 2 April 2024, the day of signature (čl. 73 st. 1). -/
def ugovor : Norm Situacija Postupanje where
  source := cl70
  enacted := 20240402
  scope s := s.ovajUgovor = true ∧ s.praviloCl70 = true ∧ s.produzen = false ∧ s.noviUgovor = false ∧
    s.krajRoka < s.dan
  deontic := .duty fun s c => (s.dan ≤ triMjesecaPoslije s.krajRoka ↔ c = .primjenjuje)

/-- Čl. 140 st. 3: 'Kolektivni ugovor prestaje da važi istekom roka iz stava 2. ovog član, a primjenjivaće
se najduže 90 dana nakon isteka roka na koji je zaključen.'

Conditions: a collective agreement for a fixed term (st. 2) that has run out and was not extended under
st. 4 ('može se produžiti sporazumom strana … najkasnije 30 dana prije isteka važenja'). A ceiling: after the
ninetieth day the agreement is not applied. Čl. 1 gives way where another law or a treaty provides otherwise;
a collective agreement is neither. -/
def zakon : Norm Situacija Postupanje where
  source := cl140
  scope s := s.naOdredjenoVrijeme = true ∧ s.produzen = false ∧ s.krajRoka < s.dan
  yields src := src.rank = .law ∧ src.act ≠ "Zakon o radu"
  deontic := .duty fun s c => c = .primjenjuje → s.dan ≤ devedesetiDan s.krajRoka

/-! ## The conflict -/

/-- 2 July 2027, a rule on the employees' duties (so none that favours them), no extension, no new
agreement. The term ran from 2 April 2024 to 2 April 2027. -/
def svjedok : Situacija where
  ovajUgovor := true
  naOdredjenoVrijeme := true
  praviloCl70 := true
  produzen := false
  noviUgovor := false
  povoljnijePravo := false
  krajRoka := ⟨2027, 4, 2⟩
  dan := ⟨2027, 7, 2⟩

/-- The two last days. -/
theorem rokovi : triMjesecaPoslije ⟨2027, 4, 2⟩ = ⟨2027, 7, 2⟩ ∧ devedesetiDan ⟨2027, 4, 2⟩ = ⟨2027, 7, 1⟩ := by
  decide

/-- The rule must be applied by the agreement and may not be by the law, whenever the day is within three
months and past the ninetieth day. -/
theorem sudar {s : Situacija} (h3 : s.dan ≤ triMjesecaPoslije s.krajRoka)
    (h90 : ¬ s.dan ≤ devedesetiDan s.krajRoka) : Deontic.Clash ugovor.deontic zakon.deontic s :=
  fun _ ⟨hu, hz⟩ => h90 (hz (hu.1 h3))

/-- Neither norm is settled over the other: an agreement stands below the law ('u skladu sa zakonom',
Zakon o radu čl. 141 st. 1), and the law yields only to laws. -/
theorem nerijeseno : ¬ Settled ugovor zakon ∧ ¬ Settled zakon ugovor :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => by cases h.1)

/-- **BIH-2414.** On 2 July 2027 the term has run out, and three months from 2 April 2027 have not passed:
čl. 70 has the agreement's rules applied. It is the ninety-first day: čl. 140 st. 3 no longer allows it. -/
theorem conflict : GenuineConflict ugovor zakon :=
  ⟨svjedok,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, sudar (by decide) (by decide)⟩,
    nerijeseno⟩

/-! ## Controls -/

/-- If the term is held to end a day earlier (three full years from 2 April 2024 end with 1 April 2027), the
clash is on 1 July 2027 instead. -/
theorem conflict_dan_ranije : GenuineConflictAt ugovor zakon
    { svjedok with krajRoka := ⟨2027, 4, 1⟩, dan := ⟨2027, 7, 1⟩ } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, sudar (by decide) (by decide)⟩, nerijeseno⟩

/-- The clause for the most favourable right as an exception of the ceiling (Zakon o radu čl. 19 st. 3: 'Ako
je neko pravo iz radnog odnosa različito uređeno …, primjenjuje se za radnika najpovoljnije pravo osim ako to
ovim zakonom nije izričito zabranjeno'; so too čl. 97 st. 2 of the canton's law on police officials). How long
an agreement applies is not itself a right from employment; this is the wider reading. -/
def zakonUzPovoljnije : Norm Situacija Postupanje :=
  { zakon with exceptions := [{ source := { cl140 with article := "čl. 19 st. 3" },
                                holds := fun s => s.povoljnijePravo = true }] }

/-- The conflict stays also on that reading: čl. 70 carries on the rules on duties too, and those are no
more favourable right. -/
theorem conflict_uz_povoljnije : GenuineConflict ugovor zakonUzPovoljnije :=
  ⟨svjedok,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩,
      ⟨⟨rfl, rfl, by decide⟩, by
        intro e he h
        cases he with
        | head => cases h
        | tail _ he => cases he⟩,
      sudar (by decide) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => by cases h.1)⟩

/-- For a rule that is a more favourable right nothing would collide on that reading. -/
theorem nema_sudara_povoljnije {s : Situacija} (h : s.povoljnijePravo = true) :
    ¬ Collide ugovor zakonUzPovoljnije s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- Čl. 70 read as a ceiling alone, which orders no application on any day. -/
def ugovorSamoNajduze : Norm Situacija Postupanje :=
  { ugovor with deontic := .duty fun s c => c = .primjenjuje → s.dan ≤ triMjesecaPoslije s.krajRoka }

/-- Then nothing collides: not applying the rule keeps both. The conflict rests on 'i dalje se
primjenjuju' as an order. -/
theorem nema_sudara_samo_najduze (s : Situacija) : ¬ Collide ugovorSamoNajduze zakon s :=
  fun h => h.2.2 .nePrimjenjuje ⟨(fun e => by cases e), (fun e => by cases e)⟩

/-- An agreement extended by the parties (čl. 140 st. 4) is outside both norms. -/
theorem nema_sudara_produzen {s : Situacija} (h : s.produzen = true) : ¬ Collide ugovor zakon s := by
  intro hc
  have := hc.1.1.2.2.1
  rw [h] at this
  cases this

/-- Up to the ninetieth day both are kept by applying the rule, if three months have not passed. -/
theorem nema_sudara_do_90 {s : Situacija} (h3 : s.dan ≤ triMjesecaPoslije s.krajRoka)
    (h90 : s.dan ≤ devedesetiDan s.krajRoka) : ¬ Collide ugovor zakon s :=
  fun h => h.2.2 .primjenjuje ⟨⟨fun _ => rfl, fun _ => h3⟩, fun _ => h90⟩

end BihLaw.Findings.Bih2414CrossCheck
