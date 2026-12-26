import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2417 (rejected): an institution that does not meet the prescribed conditions: a period to remove the defects (Uredba o ustanovama čl. 44) and a temporary ban (Zakon o inspekcijama čl. 117 tač. 13)

Uredba sa zakonskom snagom o ustanovama ("UU", Službeni list RBiH 6/92, 8/93, 13/94; read in an unofficial consolidation, 13/94 not read);
Zakon o inspekcijama Federacije Bosne i Hercegovine ("ZoI", 73/14, 19/17). Decided in MH-1823.

* UU čl. 44 st. 1: "Ako nadležni organ uprave u vršenju nadzora nad zakonitosti rada utvrdi da ustanova ne ispunjava propisane uslove rješenjem
  će odrediti rok za otklanjanje nedostataka." St. 2: "Ako u određenom roku nedostaci ne budu otklonjeni, organ uprave iz stava 1. ovog člana
  rješenjem će zabraniti rad ustanove i o tome obavijestiti osnivača." St. 3: "Pravosnažno rješenje o trajnoj zabrani rada organ iz stava 1.
  ovog člana dostavlja osnivaču, nadležnom sudu i organu koji vodi poseban registar, radi brisanja ustanove iz sudskog i posebnog registra."
* UU čl. 52 st. 1 tač. 3: the institution ends "ako je ustanovi izrečena mjera zabrane obavljanja djelatnosti zbog toga što ne ispunjava uslove
  u skladu sa zakonom, a u roku određenom u izrečenoj mjeri nije ispunila te uslove".
* ZoI čl. 117 tač. 13: "ako inspektor u vršenju redovnog inspekcijskog nazora utvrdi da subjekt nadzora ne ispunjava uvjete za obavljanje
  djelatnosti, naredit će privremenu zabranu obavljanja djelatnosti do ispunjenja propisanih uvjeta".

**Why it is no conflict.** The two bans are different measures. The ban of UU čl. 44 st. 2 is the permanent one (st. 3: "o trajnoj zabrani
rada"), after which the institution is struck from the registers; it needs a period that passed in vain. The ban of ZoI čl. 117 tač. 13 is
temporary and ends when the conditions are met. UU čl. 44 orders a period; it does not say that the institution may work during it. UU čl. 52
st. 1 tač. 3 itself knows a ban with a period in it for meeting the conditions. So one decision that sets a period and bans the
activity until the conditions are met honours both (`not_genuine`). That čl. 44 leaves room for a temporary ban is read from these
three provisions together; no article says it in so many words.

**The questions of the candidate.**

* ZoI čl. 178 st. 3 ends federal laws "u dijelu koji regulira jedinstveni postupak i procesne radnje inspekcijskog nadzora". A period and a ban
  are administrative measures, which ZoI keeps apart from procedural actions (čl. 3 tač. 1 and 3) and for which it refers to special
  regulations (čl. 2 tač. 4 b, čl. 117 tač. 1, 3, 15). So čl. 44 is read as not ended. If it were ended, nothing would be left to collide.
* The body: ZoI čl. 2 tač. 3 calls inspection "vrsta upravnog nadzora" over "zakonitost rada"; so one body can be under both. The theorem
  takes that case. Where the bodies differ, each gives its own order, and the two can stand together in the same way.
* ZoI čl. 13 st. 1 (the milder measure "ako se tom mjerom postiže svrha") with čl. 117 tač. 1 (a period, as special regulations set it) takes
  cases out of tač. 13. It is left out of the norm below: without it the norm reaches further, so the theorem holds with it too.

**The reading not taken**: čl. 44 forbids every ban before the period has passed. Then the two collide (`collide_if_no_interim_ban`), and the
ZoI is settled over the UU as the later law (`settled_if_no_interim_ban`): čl. 44 is not strictly narrower, since it also covers findings made
outside a regular inspection. Only if čl. 44 is also cut down to regular inspections would the pair be genuine
(`genuine_if_also_regular_only`); its text has no such limit.
-/

namespace BihLaw.Findings.Bih2417

open BihLaw

/-- A finding made in supervising the lawful work of a supervised person. -/
structure Case where
  /-- the supervised person is an institution ("ustanova") -/
  institution : Bool
  /-- the finding is made by an inspector in a regular inspection ("u vršenju redovnog inspekcijskog nazora") -/
  regularInspection : Bool
  /-- the prescribed conditions for the activity are not met -/
  conditionsUnmet : Bool
  deriving Repr

/-- What is ordered on that finding, before any period has passed. -/
structure Order where
  /-- a period to remove the defects is set -/
  periodSet : Bool
  /-- the activity is banned until the conditions are met -/
  temporaryBan : Bool
  /-- the institution's work is banned for good (UU čl. 44 st. 2, 3) -/
  permanentBan : Bool
  deriving Repr

def uuSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Uredba sa zakonskom snagom o ustanovama",
    gazette := "Službeni list Republike Bosne i Hercegovine 6/92, 8/93, 13/94", article := "čl. 44 st. 1, 2" }

def zoiSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article := "čl. 117 tač. 13" }

/-- UU čl. 44 st. 1, 2 (quoted above). Conditions: an institution; the supervising body finds that it does not meet the prescribed conditions,
in whatever supervision of lawful work. Compliant: a period is set, and the ban of st. 2 is not yet pronounced. `enacted`: the decree is of
3 June 1992 and in force on publication (čl. 65), whose day was not found; only its order before 2014 matters. -/
def periodFirst : Norm Case Order :=
  { source := uuSrc
    enacted := 19920603
    scope := fun s => s.institution = true ∧ s.conditionsUnmet = true
    deontic := .duty fun _ o => o.periodSet = true ∧ o.permanentBan = false }

/-- ZoI čl. 117 tač. 13 (quoted above). Conditions: an inspector, in a regular inspection, finds that the supervised person does not meet the
conditions for the activity. Compliant: a temporary ban until they are met. In force on 11 September 2014 (čl. 180). -/
def temporaryBanAtOnce : Norm Case Order :=
  { source := zoiSrc
    enacted := 20140911
    scope := fun s => s.regularInspection = true ∧ s.conditionsUnmet = true
    deontic := .duty fun _ o => o.temporaryBan = true }

/-- A decision that sets a period and bans the activity until the conditions are met honours both, so in no case is there a conflict. -/
theorem not_genuine : ¬ GenuineConflict periodFirst temporaryBanAtOnce :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨true, true, false⟩ ⟨⟨rfl, rfl⟩, rfl⟩

/-- Both norms do govern one case: an institution found in a regular inspection to lack a condition. -/
theorem both_apply : periodFirst.applies ⟨true, true, true⟩ ∧ temporaryBanAtOnce.applies ⟨true, true, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩⟩

/-! ## The reading not taken -/

/-- UU čl. 44 if it forbade every ban, also a temporary one, before the period has passed. -/
def noInterimBan : Norm Case Order :=
  { periodFirst with deontic := .duty fun _ o => o.periodSet = true ∧ o.permanentBan = false ∧ o.temporaryBan = false }

theorem collide_if_no_interim_ban : Collide noInterimBan temporaryBanAtOnce ⟨true, true, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.2.2.symm.trans h2)⟩

/-- On that reading the later ZoI prevails: čl. 44 also covers findings outside a regular inspection, so it is not strictly narrower. -/
theorem settled_if_no_interim_ban : Settled temporaryBanAtOnce noInterimBan := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact not_moreSpecific_of (a := noInterimBan) (b := temporaryBanAtOnce) (t := ⟨true, false, true⟩)
      ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1) hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Čl. 44 on that reading and, against its text, for regular inspections only. -/
def noInterimBanRegularOnly : Norm Case Order :=
  { noInterimBan with scope := fun s => s.institution = true ∧ s.regularInspection = true ∧ s.conditionsUnmet = true }

/-- Only with both changes would the pair be a genuine conflict (earlier special law against later general law). -/
theorem genuine_if_also_regular_only : GenuineConflict noInterimBanRegularOnly temporaryBanAtOnce := by
  refine ⟨⟨true, true, true⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.2.2.symm.trans h2)⟩, ?_⟩
  exact unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => h.2, ⟨false, true, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih2417
