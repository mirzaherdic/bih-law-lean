import BihLaw.Defeasible

/-!
# BIH-3087: election of the council of a city formed of several municipalities in Unsko-sanski kanton: by the voters directly (USK Zakon o lokalnoj samoupravi čl. 18 st. 1) vs by the councils of those municipalities (Izborni zakon BiH čl. 13.10 st. 1)

Formalized in MH-1740, from a lead of MH-1394.

**Against the Constitution čl. VI.A st. 4** (what MH-1740 was asked to look at) nothing collides. St. 4 fixes an equal number of councillors from each
municipality and leaves the 'izborna procedura' to the city's statute, which must agree with cantonal legislation ('(2) Grad ima
statut koji mora biti u skladu sa … kantonalnim zakonodavstvom'). It does not say who elects them, and voters can elect an equal number from each. The pair
that collides is the one with the Izborni zakon.

Modelling choices.
* Situation: a unit of local self-government in the canton whose council is to be elected; a city by the number of municipalities that formed it (USK čl. 8
  st. 2 has cities formed by two or more municipalities). Conduct: who elects.
* The state norm covers a city that 'općine … sačinjavaju', in the plural; a city that one municipality became is left outside it, the narrower reading.
* 'Na način utvrđen zakonom' (čl. 18 st. 1) leaves the manner of the election to the law, not the electors, whom the same sentence names. Read as leaving
  them too, the cantonal norm would yield to the Izborni zakon: `settled_if_manner_covers_electors`.
* The seats for national minorities (Izborni zakon čl. 13.14) follow their own rules and are left out of both norms.
* A state and a cantonal law: neither the later nor the special one prevails. `enacted` of the consolidated state text is left out.
-/

namespace BihLaw.Findings.Bih3087

open BihLaw

/-- A unit of local self-government in the canton (USK čl. 3). -/
inductive LocalUnit where
  | municipality
  /-- a city, by the number of municipalities that formed it -/
  | city (municipalities : Nat)
  deriving Repr

/-- A unit and whether its council is to be elected. -/
structure Case where
  place : LocalUnit
  councilToBeElected : Bool
  deriving Repr

/-- Who elects the members of the council. -/
inductive Elector where
  | voters
  | municipalCouncils
  deriving Repr, DecidableEq

/-- USK čl. 18 st. 1: "Članove vijeća biraju demokratskim putem birači na neposrednim i tajnim izborima na cijelom području općine/grada na način utvrđen
zakonom", with čl. 17: "Predstavnički organ jedinice lokalne samouprave je općinsko vijeće u općini, a gradsko vijeće u gradu (u daljnjem tekstu: vijeće)."
In force on 28. 5. 2011 (čl. 101). -/
def cantonLaw : Norm Case Elector :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona",
                gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article := "čl. 18 st. 1" }
    enacted := 20110528
    scope := fun c => c.councilToBeElected = true
    deontic := .duty fun _ e => e = .voters }

/-- Izborni zakon čl. 13.10 st. 1: "Članove gradskog vijeća, odnosno skupštine grada biraju općinska vijeća, odnosno skupštine općina koje sačinjavaju taj
grad." Condition: a city that municipalities make up. -/
def stateLaw : Norm Case Elector :=
  { source := { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
                article := "čl. 13.10 st. 1" }
    scope := fun c => c.councilToBeElected = true ∧ ∃ n, c.place = .city n ∧ 2 ≤ n
    deontic := .duty fun _ e => e = .municipalCouncils }

/-- For the council of every city of two or more municipalities the two collide. -/
theorem collide (n : Nat) (h : 2 ≤ n) : Collide cantonLaw stateLaw ⟨.city n, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, n, rfl, h⟩,
    fun _ hc => Elector.noConfusion (hc.1.symm.trans hc.2)⟩

/-- The witness in words: two municipalities of the canton have united in a city and its council is to be elected. The cantonal law has the voters of the
whole city elect it directly; the state law has the two municipal councils do so. -/
theorem conflict : GenuineConflict cantonLaw stateLaw :=
  ⟨⟨.city 2, true⟩, collide 2 (Nat.le_refl 2), unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: for a municipality, or a city that one municipality became, nothing collides. -/
theorem no_collision_single_municipality {c : Case} (h : c.place = .municipality ∨ c.place = .city 1) : ¬ Collide cantonLaw stateLaw c := by
  intro hc
  obtain ⟨n, hn, h2⟩ := hc.2.1.1.2
  rcases h with h | h
  · exact LocalUnit.noConfusion (h.symm.trans hn)
  · have h1 : 1 = n := LocalUnit.city.inj (h.symm.trans hn)
    omega

/-- The reading not taken: 'na način utvrđen zakonom' leaves also the electors to the Izborni zakon. -/
def cantonLawYielding : Norm Case Elector :=
  { cantonLaw with yields := fun src => src.act = "Izborni zakon Bosne i Hercegovine" }

theorem settled_if_manner_covers_electors : Settled stateLaw cantonLawYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3087
