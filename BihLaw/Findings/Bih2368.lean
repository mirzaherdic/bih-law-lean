import BihLaw.Defeasible

/-!
# BIH-2368: judge of a Brčko court who has permanently lost the capacity to work or is finally convicted: the mandate ends (Zakon o VSTV čl. 88 st. 1 tač. f, g) vs lasts for life save for resignation, retirement at 70 or dismissal for a proven breach of duty (Statut Brčko distrikta čl. 73 st. 1)

Formalized in MH-1783.

* Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine (Službeni glasnik BiH 25/04 to 50/24), čl. 88 st. 1: 'Mandat sudije ili tužioca prestaje: … f) ako se dokaže na osnovu medicinske dokumentacije da
  je trajno izgubio radnu sposobnost za vršenje dužnosti sudije ili tužioca. g) kada je pravosnažnom presudom osuđen za krivično djelo za koje je zakonom predviđena kazna zatvora.' St. 4: under tač. f the mandate
  ends 'na dan koji utvrdi Vijeće', under tač. g 'na dan pravosnažnosti presude'. The act covers the courts of the District (čl. 17 tač. 1).
* Statut Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 17/08, 39/09, 40/26), čl. 73 st. 1: 'Svako imenovanje sudija u Distriktu je doživotno, osim u slučaju ostavke ili obaveznog penzionisanja s
  navršenih sedamdeset (70) godina života ili ukoliko su smijenjeni zbog dokazanog kršenja dužnosti.'

**The list is closed and narrower than those of the entities' constitutions**: retirement only at 70, so not early retirement for loss of capacity; dismissal only for a proven breach of duty, so not for illness, and not for
a conviction as such. The other reading, not taken: the list is not closed for what the law on the Council adds (`apart_if_list_open`).

**Priority.**
* Zakon o VSTV čl. 93: 'Zakoni ili zakonske odredbe sadržane u zakonima koji su na snazi u … Brčko Distriktu … moraju se uskladiti s ovim zakonom, a one odredbe koje nisu u skladu s ovim zakonom prestaju da važe.' It does not
  reach the Statute, for two reasons. The Statute is not one of the District's laws: its own čl. 1 st. 4 speaks of 'zakoni i odluke svih vlasti Distrikta' beside 'ovaj statut' (st. 3, 7). And the clause is of 1 June 2004 and
  speaks of what was then in force; the present Statute is the Revised Statute, in force since 6 May 2008. If the clause did reach čl. 73, it would have ended it so far as it differs, and nothing would collide
  (`apart_if_clause_reaches`).
* Statut čl. 1 st. 4: 'Ustav Bosne i Hercegovine, kao i važeći zakoni i odluke institucija Bosne i Hercegovine, direktno su primjenljivi na cijeloj teritoriji Distrikta. Zakoni i odluke svih vlasti Distrikta moraju biti u skladu s
  važećim zakonima i odlukama institucija Bosne i Hercegovine.' So the state law binds in the District and is likely the one to apply; that does not remove the collision (as in BIH-0333).
* Statut čl. 70: the Council appoints and dismisses the District's judges 'prema odredbama ovog statuta i primjenjivim zakonima Bosne i Hercegovine': both together, neither before the other.
* Two legal orders, no clause by which one norm gives way to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih2368

open BihLaw

/-- A judge of the Basic or the Appellate Court of the District. -/
structure Judge where
  age : Nat
  resigned : Bool
  /-- dismissed for a proven breach of duty -/
  dismissedForBreach : Bool
  /-- medical documents prove the permanent loss of the capacity to work as a judge -/
  incapacityProven : Bool
  /-- the day the Council set for the end of the mandate (čl. 88 st. 4) has come -/
  councilDayCome : Bool
  /-- convicted by a final judgment of an offence for which the law provides imprisonment -/
  finallyConvicted : Bool
  deriving DecidableEq, Repr

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- Tač. f with st. 4 (quoted above). Conditions: the loss is proven; the Council's day has come. Conduct: the judge is held to be in office (`true`). Compliant: not. -/
def endsForIncapacity : Norm Judge Bool :=
  { source := stateLaw "čl. 88 st. 1 tač. f, st. 4"
    scope := fun j => j.incapacityProven = true ∧ j.councilDayCome = true
    deontic := .duty fun _ c => c = false }

/-- Tač. g with st. 4 (quoted above). Condition: such a final conviction. Compliant: the judge is not held to be in office. -/
def endsForConviction : Norm Judge Bool :=
  { source := stateLaw "čl. 88 st. 1 tač. g, st. 4"
    scope := fun j => j.finallyConvicted = true
    deontic := .duty fun _ c => c = false }

/-- Statut čl. 73 st. 1 (quoted above). Conditions: none of the three ways out. Compliant: the judge is held to be in office. -/
def forLife : Norm Judge Bool :=
  { source :=
      { jurisdiction := .brcko, rank := .constitution, act := "Statut Brčko distrikta Bosne i Hercegovine",
        gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09, 40/26", article := "čl. 73 st. 1" }
    scope := fun j => j.resigned = false ∧ j.age < 70 ∧ j.dismissedForBreach = false
    deontic := .duty fun _ c => c = true }

theorem clash (a : Norm Judge Bool) (ha : a.deontic = .duty fun _ c => c = false) (j : Judge) : Deontic.Clash a.deontic forLife.deontic j := by
  rw [ha]
  exact fun c ⟨h1, h2⟩ => Bool.noConfusion ((show c = false from h1).symm.trans (show c = true from h2))

/-- 55 years old, for good unable to work; the Council has set the day and it has come. -/
def ill : Judge := ⟨55, false, false, true, true, false⟩

/-- Witness: `ill`. The state law ends the mandate; the Statute names no way out that is met. -/
theorem conflict : GenuineConflict endsForIncapacity forLife :=
  ⟨ill, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩, clash _ rfl _⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- 55 years old, finally convicted of an offence that has nothing to do with the office; no dismissal. -/
def convicted : Judge := ⟨55, false, false, false, false, true⟩

/-- The same for tač. g. -/
theorem conflict_convicted : GenuineConflict endsForConviction forLife :=
  ⟨convicted, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩, clash _ rfl _⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. 73 st. 1 with the cases of tač. f and g taken out by the provision `src`. -/
def forLifeExcept (src : Source) : Norm Judge Bool :=
  { forLife with exceptions := [⟨src, fun j => endsForIncapacity.scope j ∨ endsForConviction.scope j⟩] }

theorem apart_except (src : Source) (j : Judge) :
    ¬ Collide endsForIncapacity (forLifeExcept src) j ∧ ¬ Collide endsForConviction (forLifeExcept src) j :=
  ⟨fun ⟨h1, h2, _⟩ => h2.2 _ (List.mem_singleton.mpr rfl) (Or.inl h1.1), fun ⟨h1, h2, _⟩ => h2.2 _ (List.mem_singleton.mpr rfl) (Or.inr h1.1)⟩

/-- Control, a reading not taken: the list is open for the grounds of the law on the Council. -/
theorem apart_if_list_open (j : Judge) :
    ¬ Collide endsForIncapacity (forLifeExcept (stateLaw "čl. 88 st. 1")) j ∧ ¬ Collide endsForConviction (forLifeExcept (stateLaw "čl. 88 st. 1")) j :=
  apart_except _ j

/-- Control, a reading not taken: čl. 93 ended čl. 73 of the Statute so far as it differs. -/
theorem apart_if_clause_reaches (j : Judge) :
    ¬ Collide endsForIncapacity (forLifeExcept (stateLaw "čl. 93")) j ∧ ¬ Collide endsForConviction (forLifeExcept (stateLaw "čl. 93")) j :=
  apart_except _ j

end BihLaw.Findings.Bih2368
