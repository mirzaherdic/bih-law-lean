import BihLaw.Defeasible

/-!
# BIH-2128: at most 3 % of the places in homes in Kanton Sarajevo for residents of the rest of the Federation

* FBiH Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (FZ; Službene novine Federacije BiH 36/99 to 16/23):
  čl. 43 st. 2: 'Ustanova je dužna primiti na smještaj lice koje uputi centar za socijalni rad.' St. 3: 'Izuzetno od odredbe stava 2. ovog člana, ustanova
  može uskratiti prijem upućenog lica u slučaju popunjenosti kapaciteta, kao i u slučaju da, s obzirom na svoju djelatnost, nije u mogućnosti pružiti
  odgovarajuće usluge korisnika.' Čl. 50: 'U obavljanju djelatnosti ustanove ne smiju uspostavljati nikakva ograničenja u pogledu teritorijalne, …
  pripadnosti korisnika tih ustanova'.
* Kanton Sarajevo Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KZ; Službene novine Kantona Sarajevo 38/14 to 13/25)
  čl. 58b st. 1: 'Izuzetno od člana 7. ovog zakona, ustanova može na smještaj primiti i osobu koja ima prebivalište na teritoriji Federacije Bosne i
  Hercegovine, a najviše do 3% smještajnog kapaciteta ustanove.'

**Readings.**

* 'centar za socijalni rad' in FZ čl. 43 is any centre: the article does not restrict it, and FZ čl. 42 st. 1 has the centre of the person's residence decide on
  the placement, wherever the institution is.
* 'popunjenost kapaciteta' means that the places are taken. KZ čl. 58b itself measures the quota as a share of the 'smještajni kapacitet', so the capacity is the
  whole, not the quota. FZ čl. 50 excludes reading a limit by territory into the exception. If it did cover a used-up quota, nothing would collide
  (`no_collision_if_quota_is_capacity`).
* FZ čl. 49 st. 1 ('Osnivanje i rad ustanova … uređuje se propisom kantona') leaves the canton the founding and work of institutions; čl. 43 and 50 stand in the same
  law and bind them in that work, and FZ čl. 8 has the canton regulate 'u skladu sa … ovim zakonom'.
* FZ čl. 50 is addressed to the institutions. The proof rests on čl. 43 st. 2 and uses čl. 50 for the reading only.

**Priority.** Two legal orders; no clause of the federal law yields to the canton here.
-/

namespace BihLaw.Findings.Bih2128

open BihLaw

/-- A person whom a centre for social work refers to an institution of social protection in Kanton Sarajevo. -/
structure Referral where
  /-- The number of places of the institution ('smještajni kapacitet'). -/
  places : Nat
  /-- Places taken. -/
  taken : Nat
  /-- Places taken by persons of KZ čl. 58b st. 1: residence in the Federation outside the canton. -/
  takenFromOutside : Nat
  /-- The person has residence in the Federation outside Kanton Sarajevo. -/
  residesOutside : Bool
  /-- The person had residence in the canton on 30. 4. 1992 and has the established status of a returnee (KZ čl. 7 st. 2). -/
  returneeOf1992 : Bool
  /-- A centre for social work has decided on the placement (FZ čl. 41, 42 st. 1) and refers the person. -/
  referredByCentre : Bool
  /-- Barred from the rights of the federal law: not a citizen of BiH, convicted of a crime named in FZ čl. 7 st. 1, or with the same right under other
  regulations (FZ čl. 7 st. 1, 2, 4). Added after the cross-check (MH-3084). -/
  barredByArt7 : Bool
  /-- The institution can, given its activity, provide the services the person needs (FZ čl. 43 st. 3). -/
  canServe : Bool

inductive Act where
  | takeIn
  | refuse
  deriving DecidableEq, Repr

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := article }

/-- With one more person of KZ čl. 58b st. 1 the share stays within 3 % of the places. -/
def WithinQuota (s : Referral) : Prop := 100 * (s.takenFromOutside + 1) ≤ 3 * s.places

/-- The places are full. -/
def Full (s : Referral) : Prop := s.places ≤ s.taken

/-- FZ čl. 43 st. 2 (quoted above). Condition encoded: referred by a centre for social work. Exceptions: the two of st. 3, `full` being the reading of
'popunjenost kapaciteta', and FZ čl. 7. -/
def mustAdmitWith (full : Referral → Prop) : Norm Referral Act :=
  { source := federal "čl. 43 st. 2"
    scope := fun s => s.referredByCentre = true
    exceptions :=
      [ { source := federal "čl. 43 st. 3", holds := full },
        { source := federal "čl. 43 st. 3", holds := fun s => s.canServe = false },
        { source := federal "čl. 7 st. 1, 2, 4", holds := fun s => s.barredByArt7 = true } ]
    deontic := .duty fun _ a => a = .takeIn }

/-- The reading adopted: the capacity is full when every place is taken. -/
def mustAdmit : Norm Referral Act := mustAdmitWith Full

/-- KZ čl. 58b st. 1 (quoted above). Conditions encoded: the person has residence in the Federation outside the canton; the placement goes through a centre (private
contracts have their own limit of 30 %, KZ čl. 58c). Compliant: the person is admitted only within the 3 %. Exception: KZ čl. 7 st. 2, persons who have the rights of
the law as residents of 1992. -/
def quota : Norm Referral Act :=
  { source := cantonal "čl. 58b st. 1"
    scope := fun s => s.residesOutside = true ∧ s.referredByCentre = true
    exceptions := [{ source := cantonal "čl. 7 st. 2", holds := fun s => s.returneeOf1992 = true }]
    deontic := .duty fun s a => a = .takeIn → WithinQuota s }

/-- Witness: a home for old persons in Sarajevo with 100 places, 80 taken, 3 of them by residents of other cantons. The centre for social work in Zenica places a
person who lives there and refers them to the home, which can give the care needed. -/
def witness : Referral :=
  { places := 100, taken := 80, takenFromOutside := 3, residesOutside := true, returneeOf1992 := false, referredByCentre := true,
    barredByArt7 := false, canServe := true }

/-- Wherever a place is free, the home can serve the person and the quota is used up, the two duties cannot both be met. -/
theorem collide (s : Referral) (hr : s.referredByCentre = true) (ho : s.residesOutside = true) (hn : s.returneeOf1992 = false)
    (hb : s.barredByArt7 = false) (hc : s.canServe = true) (hf : ¬ Full s) (hq : ¬ WithinQuota s) : Collide mustAdmit quota s := by
  refine ⟨⟨hr, ?_⟩, ⟨⟨ho, hr⟩, ?_⟩, fun a h => hq (h.2 h.1)⟩
  · intro e h
    simp only [mustAdmit, mustAdmitWith, List.mem_cons, List.not_mem_nil, or_false] at h
    rcases h with h | h | h <;> subst h
    · exact hf
    · simp [hc]
    · simp [hb]
  · intro e h
    cases List.mem_singleton.1 h
    simp [hn]

/-- The home must admit the person, because a centre referred them and 20 places are free; under the cantonal law it may not, because a fourth resident of
another canton would be more than 3 of 100. -/
theorem conflict : GenuineConflict mustAdmit quota :=
  ⟨witness, collide witness rfl rfl rfl rfl rfl (by unfold Full witness; decide) (by unfold WithinQuota witness; decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if a used-up quota counted as 'popunjenost kapaciteta', nothing would collide. -/
theorem no_collision_if_quota_is_capacity (s : Referral) :
    ¬ Collide (mustAdmitWith fun s => Full s ∨ (s.residesOutside = true ∧ ¬ WithinQuota s)) quota s := by
  intro ⟨ha, hb, hc⟩
  have h := ha.2 _ (List.Mem.head _)
  exact hc .takeIn ⟨rfl, fun _ => Classical.byContradiction fun hq => h (.inr ⟨hb.1.1, hq⟩)⟩

/-- Control: within the 3 % admission meets both. -/
theorem no_collision_within_quota (s : Referral) (h : WithinQuota s) : ¬ Collide mustAdmit quota s :=
  fun ⟨_, _, hc⟩ => hc .takeIn ⟨rfl, fun _ => h⟩

/-- A home of 33 places or fewer may admit nobody from outside at all. -/
theorem small_home (s : Referral) (h : s.places ≤ 33) : ¬ WithinQuota s := by
  unfold WithinQuota; omega

end BihLaw.Findings.Bih2128
