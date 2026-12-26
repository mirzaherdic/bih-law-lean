import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2318: minor child of a person who acquired citizenship: procedure discontinued without proof that the foreign citizenship ended (state guarantee rulebook 7/14 čl. 2 st. 3, čl. 3) vs a right to citizenship on residence alone (Zakon o državljanstvu BiH čl. 11 st. 1)

Formalized in MH-1757. Zakon o državljanstvu Bosne i Hercegovine (official consolidated text 22/16); Pravilnik o izdavanju garancije u postupku
sticanja državljanstva Bosne i Hercegovine (7/14).

* Law čl. 11 st. 1: 'Dijete mlađe od 18 godina čiji je jedan roditelj stekao državljanstvo BiH ima pravo da dobije državljanstvo BiH
  naturalizacijom ako ono ima odobren privremeni ili stalni boravak na teritoriji Bosne i Hercegovine.' St. 2: the parent with citizenship applies;
  'Ako je dijete starije od 14 godina, zahtijeva se njegov pristanak.'
* Law čl. 9 st. 2: 'Naturalizacija neće biti odobrena, čak ako podnosilac zahtjeva ispunjava opće uslove …', where there are grounds to suspect a
  danger, or it is not in the interest of BiH.
* Rulebook čl. 3 st. 1: 'Strancu koji ima strano državljanstvo, a koji je podnio zahtjev za sticanje državljanstva BiH, u smislu odredaba čl. 9.,
  10., 11., … Zakona, … može se na njegov zahtjev izdati garancija da će steći državljanstvo BiH, ako se odrekne stranog državljanstva ili ako mu
  strano državljanstvo prestane na drugi način.' St. 2: 'Podnesak iz stava 1. ovog člana sadrži dva zahtjeva: …'
* Rulebook čl. 2 st. 3: 'Ako stranac iz člana 2. stav 1. Pravilnika ne dostavi dokaz o prestanku stranog državljanstva u roku važenja garancije
  postupak se obustavlja, osim u slučaju iz člana 5. stav 2. Pravilnika.' Čl. 4 st. 1: the guarantee is valid for two years. Čl. 5 st. 1: a
  foreigner from a state with a treaty on dual citizenship obtains no guarantee.

**Čl. 11 does not bring in the conditions of čl. 9 st. 1.** Čl. 12 to 15 say so where they rely on them; čl. 11 does not. It could not:
point a asks for 18 years, and čl. 11 is for those under 18, where čl. 12 st. 2 frees the child from point a in words. Nor does čl. 11 ask that
the child give up a citizenship, as čl. 9 tač. f and čl. 10 tač. b do. Čl. 9 st. 2 speaks of every naturalisation, so it is an exception here.

**The other readings.** Čl. 4 of the law lets citizens hold another citizenship only under a treaty. Read into čl. 11 as a condition, it would remove
the collision (`no_collision_if_loss_required`); čl. 4 names no such condition, and the law writes it where it wants it. And čl. 3
st. 1 gives the guarantee 'na njegov zahtjev': for a child whose parent never asked for one, čl. 2 st. 3 has no term to run
(`no_collision_without_guarantee`); st. 2 has the submission hold the request.

**Priority.** A bylaw against the law it executes; neither gives way in its text.

Modelling choices.
* Conduct: how the body closes the procedure.
* The determination under čl. 9 st. 2 is an `OpenTerm`; the theorem takes as given that the body does not find it met.
-/

namespace BihLaw.Findings.Bih2318

open BihLaw

/-- A child's application, when the body closes the procedure. -/
structure Application where
  /-- the child's age in years -/
  age : Nat
  /-- one parent acquired citizenship of BiH -/
  parentAcquired : Bool
  /-- the parent with citizenship applied in the child's name -/
  parentApplied : Bool
  /-- a temporary or permanent stay in BiH is granted -/
  stayGranted : Bool
  /-- the child consented -/
  consent : Bool
  /-- the child has a foreign citizenship -/
  foreignCitizen : Bool
  /-- of a state with a treaty on dual citizenship (rulebook čl. 5 st. 1) -/
  treatyState : Bool
  /-- freed from the guarantee because the citizenship cannot be given up (rulebook čl. 5 st. 2) -/
  freed : Bool
  /-- days since the guarantee came into force, if one was issued -/
  guaranteeAge : Option Nat
  /-- proof that the foreign citizenship ended was handed in -/
  proofOfLoss : Bool
  deriving Repr

/-- How the procedure is closed. -/
inductive Outcome where
  | granted
  | refused
  | discontinued
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o izdavanju garancije u postupku sticanja državljanstva Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 7/14", article }

/-- Law čl. 9 st. 2. -/
def againstInterests : OpenTerm Application :=
  { term := "ako postoje osnovani razlozi za sumnju da bi se odobravanjem naturalizacije tom licu bila ugrožena sigurnost Bosne i Hercegovine i javni red i mir, ili ako naturalizacija nije u skladu sa interesima Bosne i Hercegovine iz nekog drugog razloga"
    source := law "čl. 9 st. 2"
    decidedBy := "the entity authority that decides on the application, with the Ministry of Civil Affairs, under review by the court"
    why := "an overall assessment of the applicant's situation; the law gives no closed list of reasons" }

/-- Čl. 11 (quoted above), with `extra` for a further condition a reading may add. Conditions encoded: under 18; a parent who acquired
citizenship, and who applied; a stay; consent above 14. Exception: čl. 9 st. 2. Compliant: citizenship is granted. -/
def rightWith (extra : Application → Prop) : Norm Application Outcome :=
  { source := law "čl. 11 st. 1"
    scope := fun s => s.age < 18 ∧ s.parentAcquired = true ∧ s.parentApplied = true ∧ s.stayGranted = true ∧
      (14 < s.age → s.consent = true) ∧ extra s
    exceptions := [{ source := law "čl. 9 st. 2", holds := againstInterests.Holds }]
    deontic := .duty fun _ o => o = .granted }

def right : Norm Application Outcome := rightWith fun _ => True

/-- Rulebook čl. 2 st. 3 with čl. 3 st. 1, 4 st. 1 and 5 st. 1 (quoted above). Conditions encoded: a foreign citizenship; an application under
čl. 11 of the law, the ground looked at here; a guarantee was issued and its two years (730 days) are over; no proof. Exceptions: čl. 5 st. 2
(named in the paragraph) and st. 1. Compliant: the procedure is discontinued. -/
def discontinue : Norm Application Outcome :=
  { source := rulebook "čl. 2 st. 3"
    scope := fun s => s.foreignCitizen = true ∧ s.parentAcquired = true ∧ s.parentApplied = true ∧
      (∃ d, s.guaranteeAge = some d ∧ 730 < d) ∧ s.proofOfLoss = false
    exceptions := [{ source := rulebook "čl. 5 st. 2", holds := fun s => s.freed = true },
      { source := rulebook "čl. 5 st. 1", holds := fun s => s.treatyState = true }]
    deontic := .duty fun _ o => o = .discontinued }

/-- A Turkish boy of twelve in Zenica with a permanent stay, whose mother became a citizen of BiH and applied for him two years and two months
ago with the request for the guarantee; no proof that his Turkish citizenship ended. -/
def zenica : Application := ⟨12, true, true, true, false, true, false, false, some 790, false⟩

theorem discontinue_applies : discontinue.applies zenica := by
  refine ⟨⟨rfl, rfl, rfl, ⟨790, rfl, by decide⟩, rfl⟩, fun e he hh => ?_⟩
  cases he with
  | head => exact Bool.noConfusion hh
  | tail _ h => cases h with
    | head => exact Bool.noConfusion hh
    | tail _ h' => cases h'

theorem right_applies (h : ¬ againstInterests.Holds zenica) : right.applies zenica := by
  refine ⟨⟨by decide, rfl, rfl, rfl, fun h => absurd h (by decide), trivial⟩, fun e he hh => ?_⟩
  cases he with
  | head => exact h hh
  | tail _ h' => cases h'

/-- Witness: `zenica`. The law gives him citizenship on a parent and a stay; the rulebook discontinues his procedure for want of proof that he
lost the citizenship he has. Taken as given: the body finds no danger and no contrary interest (čl. 9 st. 2). -/
theorem conflict (h : ¬ againstInterests.Holds zenica) : GenuineConflict discontinue right :=
  ⟨zenica,
    ⟨discontinue_applies, right_applies h, fun _ ⟨h₁, h₂⟩ => Outcome.noConfusion (h₁.symm.trans h₂)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Why čl. 11 cannot mean the conditions of čl. 9 st. 1 as well: with point a (18 years) it would have no case. -/
theorem dead_if_article9_conditions (s : Application) : ¬ (rightWith fun s => 18 ≤ s.age).scope s := by
  intro ⟨h, _, _, _, _, h'⟩
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h')

/-- Control: if čl. 11 asked for the loss of the foreign citizenship, nothing would collide. -/
theorem no_collision_if_loss_required (s : Application) :
    ¬ Collide discontinue (rightWith fun s => s.foreignCitizen = true → s.proofOfLoss = true) s :=
  fun ⟨hd, hr, _⟩ => Bool.noConfusion (hd.1.2.2.2.2.symm.trans (hr.1.2.2.2.2.2 hd.1.1))

/-- Control: nor where no guarantee was issued. -/
theorem no_collision_without_guarantee (s : Application) (h : s.guaranteeAge = none) : ¬ Collide discontinue right s := by
  intro ⟨hd, _, _⟩
  obtain ⟨d, hs, _⟩ := hd.1.2.2.2.1
  exact Option.noConfusion (h.symm.trans hs)

end BihLaw.Findings.Bih2318
