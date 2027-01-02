import BihLaw.Defeasible

/-!
# BIH-4319, cross-check (MH-3952)

Second formalization, written without reading `BihLaw.Findings.Bih4319` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/canton-posavski/zakon-o-dopunskim-pravima-branitelja-u-zupaniji-posavskoj/` and
`corpus/fbih/zakon-o-pravima-branilaca-i-clanova-njihovih-porodica/`.

* Canton čl. 2 st. 3, "veteran": "pripadnik vojnih postrojbi koji je sudjelovao u pripremi za obranu i u obrani Bosne i Hercegovine, u vremenu do
  19. lipnja 1992. godine, te druga osoba koja nije bila vojni obveznik u vrijeme dragovoljnog stupanja u oružane postrojbe i ostala neprekidno u
  postrojbama do kraja rata, ili ju je ranije razvojačilo mjerodavno vojno tijelo".
* Canton čl. 2 st. 4, "dragovoljac": "osoba koja je stupila u postrojbe … od 18. rujna 1991. do 31. prosinca 1992. godine i neprekidno ostala do
  23. prosinca 1995. godine, ili ju je ranije razvojačilo mjerodavno vojno tijelo".
* Federation čl. 2 st. 2, "dobrovoljac": as the canton's veteran, but "u periodu od 18.09.1991. do 09.04.1992. godine". St. 4, "veteran": as the
  canton's "dragovoljac", word for word in substance. The two names have changed places.
* Federation čl. 2 st. 5: "Pojmovi i definicije iz ovog člana koriste se i primjenjuju kod regulisanja prava i pogodnosti u svim oblastima i
  nivoima vlasti koje se tiču branilaca i članova njihovih porodica." So the federal definitions claim the cantonal law on rights of veterans too.
* "Dragovoljac" and "dobrovoljac" are one word in two languages.
* 'Smatra se' with a list of cases is read as the whole definition: whoever meets none of them is not of that kind. An inference;
  `no_collision_if_definitions_only_add` is the other reading.
* "Kraj rata" has no date in either law: a fact here (`toEndOfWar`), and no matter for a conscript.
* Conduct: the statuses the canton gives the person when it decides about rights under its law.
-/

namespace BihLaw.Findings.Bih4319CrossCheck

open BihLaw

/-- A demobilised member of the army, the HVO or the police who took part in the defence (st. 1 of both articles). Days as `YYYYMMDD`. -/
structure Soldier where
  /-- a 'branitelj'/'branilac' in the sense of st. 1, the same in both laws for a demobilised member -/
  defender : Bool
  /-- first day of taking part in the preparation or the defence -/
  firstTookPart : Nat
  /-- day of joining the units -/
  joined : Nat
  /-- liable to military service when joining -/
  conscript : Bool
  /-- last day of unbroken service -/
  stayedTo : Nat
  /-- stayed without a break to the end of the war -/
  toEndOfWar : Bool
  /-- released earlier by the competent military body -/
  releasedEarlier : Bool

/-- The statuses the canton gives: 'veteran' and 'dragovoljac'/'dobrovoljac'. -/
structure Status where
  veteran : Bool
  volunteer : Bool

/-- Took part by the day `d`, or joined as a volunteer not liable to service and stayed to the end or was released earlier. -/
def Soldier.early (s : Soldier) (d : Nat) : Prop :=
  s.firstTookPart ≤ d ∨ (s.conscript = false ∧ (s.toEndOfWar = true ∨ s.releasedEarlier = true))

/-- Joined from 18. 9. 1991 to 31. 12. 1992 and stayed to 23. 12. 1995 or was released earlier. -/
def Soldier.long (s : Soldier) : Prop :=
  (19910918 ≤ s.joined ∧ s.joined ≤ 19921231) ∧ (19951223 ≤ s.stayedTo ∨ s.releasedEarlier = true)

def cantonLaw : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o dopunskim pravima branitelja u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 7/09, 8/14, 13/20, 11/22, 14/23", article := "čl. 2 st. 3 i 4" }

def federalLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica",
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26",
    article := "čl. 2 st. 2, 4 i 5" }

/-- čl. 2 st. 3 and 4 of the cantonal law. -/
def cantonal : Norm Soldier Status :=
  { source := cantonLaw,
    scope := fun s => s.defender = true,
    deontic := .duty fun s c => (c.veteran = true ↔ s.early 19920619) ∧ (c.volunteer = true ↔ s.long) }

/-- čl. 2 st. 2 and 4 of the federal law, by st. 5 also where a canton regulates rights of veterans. The participation of st. 2 begins on
18. 9. 1991. -/
def federal : Norm Soldier Status :=
  { source := federalLaw,
    scope := fun s => s.defender = true,
    deontic := .duty fun s c => (c.veteran = true ↔ s.long) ∧
      (c.volunteer = true ↔ 19910918 ≤ s.firstTookPart ∧ s.early 19920409 ∨
        (s.conscript = false ∧ (s.toEndOfWar = true ∨ s.releasedEarlier = true))) }

/-- Liable to service, joined on 10. 10. 1992 and stayed to 23. 12. 1995. -/
def witness : Soldier :=
  { defender := true, firstTookPart := 19921010, joined := 19921010, conscript := true, stayedTo := 19951223, toEndOfWar := true,
    releasedEarlier := false }

theorem long_witness : witness.long := by simp [Soldier.long, witness]

theorem not_early_witness : ¬ witness.early 19920619 := by simp [Soldier.early, witness]

theorem collide : Collide cantonal federal witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => not_early_witness (h.1.1.1 (h.2.1.2 long_witness))⟩

/-- For a conscript who joined in October 1992 and stayed, cantonal law says 'dragovoljac' and not 'veteran'; the federal definitions, which
bind the canton in this matter, say 'veteran'. No text gives way: the conflict is genuine. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the second status they clash too: the federal law does not call this soldier a 'dobrovoljac'. -/
theorem volunteer_clash (c : Status) (ha : (c.volunteer = true ↔ witness.long))
    (hb : (c.volunteer = true ↔ 19910918 ≤ witness.firstTookPart ∧ witness.early 19920409 ∨
      (witness.conscript = false ∧ (witness.toEndOfWar = true ∨ witness.releasedEarlier = true)))) : False := by
  have h := hb.1 (ha.2 long_witness)
  simp [Soldier.early, witness] at h

/-! ## Controls -/

/-- Without st. 5 each definition would serve its own law only. Conduct: (status under the cantonal law, status under the federal law). -/
theorem no_collision_without_st5 (s : Soldier) (c d : Status) (hc : ∀ f, cantonal.deontic = .duty f → f s c)
    (hd : ∀ f, federal.deontic = .duty f → f s d) :
    ¬ Collide
      ({ source := cantonLaw, scope := cantonal.scope, deontic := .duty fun s p => ∀ f, cantonal.deontic = .duty f → f s p.1 } :
        Norm Soldier (Status × Status))
      { source := federalLaw, scope := federal.scope, deontic := .duty fun s p => ∀ f, federal.deontic = .duty f → f s p.2 } s :=
  fun h => h.2.2 (c, d) ⟨hc, hd⟩

/-- If each definition only added persons and never said who is not one, giving both statuses would honour both laws. -/
theorem no_collision_if_definitions_only_add (s : Soldier) :
    ¬ Collide
      ({ source := cantonLaw, scope := cantonal.scope,
         deontic := .duty fun s c => (s.early 19920619 → c.veteran = true) ∧ (s.long → c.volunteer = true) } : Norm Soldier Status)
      { source := federalLaw, scope := federal.scope,
        deontic := .duty fun s c => (s.long → c.veteran = true) ∧ (s.early 19920409 → c.volunteer = true) } s :=
  fun h => h.2.2 ⟨true, true⟩ ⟨⟨fun _ => rfl, fun _ => rfl⟩, ⟨fun _ => rfl, fun _ => rfl⟩⟩

end BihLaw.Findings.Bih4319CrossCheck
