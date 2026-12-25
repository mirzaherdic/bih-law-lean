import BihLaw.Defeasible

/-!
# BIH-2274: who stands in for a mayor temporarily unable to act in Kanton 10: the chair of the council (Zakon o lokalnoj samoupravi čl. 21 st. 5) vs an official or employee of the administration whom the mayor authorises (FBiH law 19/08 čl. 7 st. 1)

Formalized in MH-1699.

Modelling choices.
* Situation: a mayor of a municipality in the canton whose term runs. Conduct: the person who performs the mayor's function meanwhile. One person
  performs it.
* 'Zamjenjuje' (19/08) and 'vršit će funkciju općinskog načelnika' (canton) are the same act: standing in for the mayor.
* 19/08 names the person the mayor authorises. Where no one was authorised it names nobody (BIH-2299), so the authorisation is a condition of
  the norm, and the cantonal rule can fill that case (`no_collision_without_authorisation`).
* The chair is not a 'dužnosnik ili djelatnik općinskih organa uprave': the chair is elected from among the councillors (čl. 17 st. 1) and presides over the
  representative body (čl. 12 st. 1), while the administration is the mayor's (čl. 12 st. 2, 24). The Izborni zakon (čl. 1.8 st. 4) makes an elected office
  incompatible with functions in executive bodies. On the reading not taken, that the mayor may authorise the chair, a mayor who does so keeps
  both laws (`no_collision_if_chair_may_be_authorised`).
* Čl. 58 st. 4 of 49/06 did not end the sentence: 49/06 does not say who stands in for the mayor.
* A federal and a cantonal law: neither the later nor the special one prevails.
-/

namespace BihLaw.Findings.Bih2274

open BihLaw

/-- A mayor in office. -/
structure Case where
  /-- the mayor is temporarily unable to perform the duty -/
  unable : Bool
  /-- the mayor is temporarily absent -/
  absent : Bool
  /-- the mayor has authorised an official or employee of the municipal administration -/
  authorised : Bool
  deriving Repr

/-- Who performs the mayor's function. -/
inductive StandIn where
  | chairOfCouncil
  | authorisedOfficial
  deriving Repr, DecidableEq

/-- 19/08 čl. 7 st. 1: "Načelnika za vrijeme privremene odsutnosti ili spriječenosti zamjenjuje dužnosnik ili djelatnik općinskih organa uprave,
kojeg on ovlasti." In force on 17. 4. 2008 (čl. 13). -/
def mayorsLaw : Norm Case StandIn :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 19/08", article := "čl. 7 st. 1" }
    enacted := 20080417
    scope := fun c => (c.absent = true ∨ c.unable = true) ∧ c.authorised = true
    deontic := .duty fun _ p => p = .authorisedOfficial }

/-- Cantonal čl. 21 st. 5, first sentence: "U slučaju da općinski načelnik privremeno nije u mogućnosti da obavlja svoju dužnost predsjedavajući
općinskog vijeća vršit će funkciju općinskog načelnika." In force on 4. 4. 1998 (čl. 50). -/
def cantonLaw : Norm Case StandIn :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o lokalnoj samoupravi",
                gazette := "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05", article := "čl. 21 st. 5" }
    enacted := 19980404
    scope := fun c => c.unable = true
    deontic := .duty fun _ p => p = .chairOfCouncil }

/-- Every mayor unable to act who has authorised an official is a collision. -/
theorem collide {c : Case} (hu : c.unable = true) (ha : c.authorised = true) : Collide mayorsLaw cantonLaw c :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr hu, ha⟩, Norm.applies_of_no_exceptions rfl hu,
    fun _ hp => StandIn.noConfusion (hp.1.symm.trans hp.2)⟩

/-- The witness in words: the mayor of a municipality in the canton is in hospital for some weeks and has authorised the head of a municipal service to
stand in. The cantonal law has the chair of the council perform the mayor's function, 19/08 the authorised official. -/
theorem conflict : GenuineConflict mayorsLaw cantonLaw :=
  ⟨{ unable := true, absent := true, authorised := true }, collide rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A mayor who has authorised no one: 19/08 names nobody and nothing collides. -/
theorem no_collision_without_authorisation {c : Case} (h : c.authorised = false) : ¬ Collide mayorsLaw cantonLaw c :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2)

/-- The reading not taken: the chair is one of those the mayor may authorise. -/
def mayorsLawChairToo : Norm Case StandIn :=
  { mayorsLaw with deontic := .duty fun _ p => p = .authorisedOfficial ∨ p = .chairOfCouncil }

theorem no_collision_if_chair_may_be_authorised (c : Case) : ¬ Collide mayorsLawChairToo cantonLaw c :=
  fun hc => hc.2.2 .chairOfCouncil ⟨Or.inr rfl, rfl⟩

end BihLaw.Findings.Bih2274
