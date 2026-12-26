import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2418 (rejected): an institution's small-scale or occasional economic activity without entry in the court register (Uredba o ustanovama čl. 11) and the ban on an activity 'bez registracije' (Zakon o inspekcijama čl. 117 tač. 12, čl. 121 st. 2)

Uredba sa zakonskom snagom o ustanovama ("UU", Službeni list RBiH 6/92, 8/93, 13/94; read in an unofficial consolidation, 13/94 not read);
Zakon o inspekcijama Federacije Bosne i Hercegovine ("ZoI", 73/14, 19/17). Decided in MH-1823.

* UU čl. 11: "Ustanova može, bez upisa u sudski registar, da obavlja privrednu djelatnost i privrednu aktivnost radi zbrinjavanja poslovno
  nesposobnih lica i profesionalnog osposobljavanja i zapošljavanja invalidnih lica, u manjem obimu ili povremeno, ako ta djelatnost odnosno
  aktivnost služi ostvarivanju djelatnosti odnosno izvršavanju poslova radi kojih je ustanova osnovana."
* ZoI čl. 117, opening words: "Kada inspektor utvrdi da subjekt nadzora ne postupa u skladu sa propisima, dužan je rješenjem naložiti
  odgovarajuće upravne mjere i to:". Tač. 12: "ako inspektor u vršenju inspekcijskog nadzora utvrdi da subjekt nadzora obavlja djelatnost bez
  registracije ili odobrenja nadležnog organa, odmah će zabraniti rad subjektu nadzora i odmah će zapečatiti poslovne prostorije ili sredstva
  rada".
* ZoI čl. 121 st. 2: the ban on the spot where the supervised person works, first indent, "bez rješenja o upisu u sudski registar nadležnog
  suda", second indent, "bez rješenja nadležnog organa za obavljanje djelatnosti".

**Why it is no conflict.** The measures of čl. 117 are for a supervised person who "ne postupa u skladu sa propisima". 'Bez registracije' in
tač. 12 is therefore the lack of a registration that some regulation requires; the ZoI requires none itself. UU čl. 11 is the regulation
that lets the institution do without the entry. So an institution within čl. 11 breaks no rule on registration, and tač. 12
does not reach it for that reason (`not_genuine`). Čl. 121 st. 2, first indent, points the same way: it asks for the supervised
person's decision on entry, and the institution has one, since it becomes a legal person by its entry (UU čl. 46 st. 3). Čl. 97 tač. 2
has the inspector record "rješenje o upisu u sudski ili drugi registar" and a decision for the activity only "ako je to posebnim
propisom utvrđeno".

The law on the registration of business entities (čl. 4 st. 1 tač. 1, čl. 5) obliges the entity to register before it begins to work; the
institution has done so. If a later law were read to require the entry of this activity too, čl. 11 would have given way to it, and the
permission, not the ban, would be gone.

Čl. 11 waives the entry only. An activity that needs a permit of another body still needs it, and without it the ban applies
(`ban_without_approval`); čl. 11 does not allow that.

**The reading not taken**: tač. 12 reaches every activity not entered, whether or not an entry is required. Then the pair would be genuine
(`genuine_if_every_unentered_activity`), an earlier special law against a later general one. It leaves out the opening words of čl. 117.
-/

namespace BihLaw.Findings.Bih2418

open BihLaw

/-- A supervised person's activity, as the inspector finds it. -/
structure Activity where
  /-- it is performed by an institution ("ustanova") -/
  institution : Bool
  /-- it is an economic activity for the care of persons without legal capacity or the training and employment of disabled persons -/
  careOrTraining : Bool
  /-- "u manjem obimu ili povremeno" -/
  smallOrOccasional : Bool
  /-- it serves the activity for which the institution was founded -/
  servesMainActivity : Bool
  /-- the supervised person is entered in the court register -/
  personEntered : Bool
  /-- this activity is entered in the court register -/
  activityEntered : Bool
  /-- a regulation, leaving UU čl. 11 aside, requires this activity to be entered -/
  entryRequired : Bool
  /-- a permit of a competent body that a regulation requires for it is missing -/
  requiredApprovalMissing : Bool
  deriving Repr

/-- What happens with the activity: it goes on, or it is stopped and the premises sealed. -/
inductive Outcome where
  | goesOn
  | bannedAndSealed
  deriving Repr, DecidableEq

/-- The conditions of UU čl. 11 on the activity. -/
def WithinArt11 (s : Activity) : Prop :=
  s.institution = true ∧ s.careOrTraining = true ∧ s.smallOrOccasional = true ∧ s.servesMainActivity = true

/-- 'Bez registracije' as a breach of a regulation: the person is not entered, or the activity is not although an entry is required and UU čl. 11
does not waive it. -/
def WithoutRequiredRegistration (s : Activity) : Prop :=
  s.personEntered = false ∨ (s.entryRequired = true ∧ s.activityEntered = false ∧ ¬ WithinArt11 s)

def uuSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Uredba sa zakonskom snagom o ustanovama",
    gazette := "Službeni list Republike Bosne i Hercegovine 6/92, 8/93, 13/94", article := "čl. 11" }

def zoiSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article := "čl. 117 tač. 12, čl. 121 st. 2" }

/-- UU čl. 11 (quoted above). Conditions: an institution, itself entered (čl. 46 st. 3); an activity of the kind, size and purpose named, not
entered in the court register. Allowed: the activity goes on without the entry; a required permit is not waived. `enacted`: the
decree is of 3 June 1992 and in force on publication (čl. 65), whose day was not found; only its order before 2014 matters. -/
def withoutEntry : Norm Activity Outcome :=
  { source := uuSrc
    enacted := 19920603
    scope := fun s => WithinArt11 s ∧ s.personEntered = true ∧ s.activityEntered = false
    deontic := .permission fun s o => o = .goesOn ∧ s.requiredApprovalMissing = false }

/-- ZoI čl. 117 tač. 12 with its opening words, čl. 121 st. 2, first and second indent (quoted above). Conditions: the activity is performed
without a registration or a permit that the regulations require. Compliant: it is banned at once and the premises are sealed. The exception of
čl. 121 st. 3 (public interest, life, health) is left out: without it the ban reaches further, so the theorem holds with it too. In force on 11
September 2014 (čl. 180). -/
def banUnregistered : Norm Activity Outcome :=
  { source := zoiSrc
    enacted := 20140911
    scope := fun s => WithoutRequiredRegistration s ∨ s.requiredApprovalMissing = true
    deontic := .duty fun _ o => o = .bannedAndSealed }

/-- Where čl. 11 lets the activity go on, no required registration is missing, so in no situation do the two collide. -/
theorem not_genuine : ¬ GenuineConflict withoutEntry banUnregistered := by
  rintro ⟨s, ⟨⟨⟨h11, hp, _⟩, _⟩, ⟨hz, _⟩, o, ⟨_, ha⟩, _⟩, _⟩
  rcases hz with (h | ⟨_, _, h⟩) | h
  · exact Bool.noConfusion (hp.symm.trans h)
  · exact h h11
  · exact Bool.noConfusion (ha.symm.trans h)

/-- The workshop of an institution for disabled persons, not entered although activities of its kind are entered as a rule. -/
def workshop : Activity := ⟨true, true, true, true, true, false, true, false⟩

/-- Čl. 11 governs the workshop and the ban does not. -/
theorem workshop_allowed : withoutEntry.applies workshop ∧ ¬ banUnregistered.applies workshop := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, rfl, rfl⟩, ?_⟩
  rintro ⟨(h | ⟨_, _, h⟩) | h, _⟩
  · exact Bool.noConfusion h
  · exact h ⟨rfl, rfl, rfl, rfl⟩
  · exact Bool.noConfusion h

/-- The same workshop on a larger scale is outside čl. 11 and is banned: the ban keeps its content. -/
theorem ban_on_larger_scale : banUnregistered.applies { workshop with smallOrOccasional := false } :=
  Norm.applies_of_no_exceptions rfl (Or.inl (Or.inr ⟨rfl, rfl, fun h => Bool.noConfusion h.2.2.1⟩))

/-- Without a permit that is required, the ban applies to the workshop too. -/
theorem ban_without_approval : banUnregistered.applies { workshop with requiredApprovalMissing := true } :=
  Norm.applies_of_no_exceptions rfl (Or.inr rfl)

/-! ## The reading not taken -/

/-- ZoI čl. 117 tač. 12 without the opening words: every activity not entered is 'bez registracije'. -/
def banEveryUnentered : Norm Activity Outcome :=
  { banUnregistered with
    scope := fun s => s.personEntered = false ∨ s.activityEntered = false ∨ s.requiredApprovalMissing = true }

/-- Only on that reading would the pair be a genuine conflict. -/
theorem genuine_if_every_unentered_activity : GenuineConflict withoutEntry banEveryUnentered := by
  refine ⟨workshop, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)), .goesOn, ⟨rfl, rfl⟩, fun h => Outcome.noConfusion h⟩, ?_⟩
  exact unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => Or.inr (Or.inl h.2.2), { workshop with institution := false }, Or.inr (Or.inl rfl),
      fun h => Bool.noConfusion h.1.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih2418
