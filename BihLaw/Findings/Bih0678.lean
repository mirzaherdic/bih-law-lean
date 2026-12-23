import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0678: a private practitioner whose licence the chamber revoked may suspend work and keep the practice (TK Zakon o zdravstvenoj zaštiti čl. 159 st. 2 and 5) vs the right to private practice ends by force of law (čl. 161 st. 1 item д)

Tuzlanski kanton, Закон о здравственој заштити Тузланског кантона (Službene novine Tuzlanskog kantona 12/25, 2/26; 2/26
applied in `corpus/`, no official consolidated text). Formalized in MH-738.

* Čl. 159 st. 1: "Здравствени радници који обављају приватну праксу могу привремено обуставити рад изузев здравственог радника
  који има закључен уговор о пружању здравствених услуга са Заводом здравственог осигурања Кантона који је дужан
  обезбиједити замјену." St. 2: "Рад се може привремено обуставити због болести, ако је здравствени радник изабран или
  именован на сталну дужност у одређеним органима власти, … у случају правомоћне судске одлуке или одузимања лиценце или
  због другог оправданог разлога." St. 4: he must request it; st. 5: "Привремена обустава рада може трајати најдуже четири
  године."; st. 6: the Ministry issues the rješenje.
* Čl. 161 st. 1: "Право на обављање приватне праксе по сили закона престаје ако лице које има одобрење за рад: … д) изгуби
  одобрење за самосталан рад-лиценца; …"; st. 2: the Ministry issues the rješenje on the end.
* Čl. 43 st. 5 defines "одобрења за самосталан рад (у даљем тексту: лиценца)"; čl. 135 is the act's only rule on revoking it
  ("Надлежна комора одузима здравственом раднику лиценцу, ако: …") and provides no temporary withdrawal.

**Readings the conflict rests on.**
1. 'Одузимање лиценце' in čl. 159 st. 2 is the revocation of čl. 135 (`Reading.revocation`), the only one the act knows.
   Chamber statutes (čl. 209 st. 2 item д) are not in `corpus/`. If they provide a temporary withdrawal and čl. 159 means
   only that (`Reading.temporaryOnly`), the licence cases do not overlap (`no_collision_temporaryOnly`).
2. Čl. 159 st. 1–2 and čl. 161 st. 1 are compared as whole rules, each with its list of grounds; their conditions cross, so
   *lex specialis* orders neither. Compared **ground by ground**, 'одузимање лиценце' is a narrower case than 'изгуби …
   лиценца' if a licence can also be lost by the expiry of its six years (čl. 134 st. 1), and then the permission would be
   *lex specialis* (`settled_ground_by_ground`). The whole-rule comparison is taken because čl. 161 itself says where a
   suspension of čl. 159 st. 2 saves the right: item ф) excepts it, and only for the public office and the consular or
   diplomatic post; item д) has no such exception. This is the finding's main doubt.

Modelling choices.
* Situation: an event in a private practitioner's life that either article names, whether he has a contract with the
  insurance fund, and whether he made the request of st. 4 in time. 'Други оправдани разлог' (čl. 159 st. 2), an open term, is
  left out of the situation type, so out of both norms.
* Conduct: his standing afterwards: whether he keeps the right to private practice, and whether he works. A suspension
  keeps the right without work, to be resumed within four years. The end of the right is a duty not to keep it.
-/

namespace BihLaw.Findings.Bih0678

open BihLaw

/-- The events the two articles name. -/
inductive Event where
  /-- 'због болести' (čl. 159) -/
  | illness
  /-- election or appointment to a permanent office, or a consular or diplomatic post (čl. 159; excepted in čl. 161 item ф) -/
  | publicOffice
  /-- another employment or independent activity (čl. 161 item ф) -/
  | otherEmployment
  /-- the chamber revokes the licence (čl. 135) -/
  | licenceRevoked
  /-- a temporary withdrawal, if a chamber statute provides one; the act does not -/
  | licenceWithdrawnTemporarily
  /-- the licence runs out after six years and is not renewed (čl. 134 st. 1) -/
  | licenceExpired
  /-- a final judgment of over six months' prison, or a safety or protective measure (čl. 161 item х) -/
  | judgmentSevere
  /-- another final court decision (čl. 159) -/
  | judgmentOther
  /-- death, permanent loss of working capacity, loss of legal capacity, loss of the premises or equipment
  (čl. 161 items а), б), ц), г) -/
  | deathIncapacityOrPremises
  deriving DecidableEq, Repr

structure Practitioner where
  event : Event
  /-- He has a contract with the Zavod zdravstvenog osiguranja (čl. 159 st. 1). -/
  fundContract : Bool
  /-- He requested the suspension in time (čl. 159 st. 4). -/
  requested : Bool
  deriving Repr

/-- His standing after the event. -/
structure Standing where
  keepsRight : Bool
  works : Bool
  deriving DecidableEq, Repr

/-- What 'одузимање лиценце' in čl. 159 st. 2 names. -/
inductive Reading where
  /-- the revocation of čl. 135, and a temporary withdrawal if there is one -/
  | revocation
  /-- a temporary withdrawal only -/
  | temporaryOnly
  deriving DecidableEq, Repr

/-- The grounds of suspension of čl. 159 st. 2. -/
def suspensionGround : Reading → Event → Bool
  | _, .illness => true
  | _, .publicOffice => true
  | _, .judgmentSevere => true
  | _, .judgmentOther => true
  | _, .licenceWithdrawnTemporarily => true
  | .revocation, .licenceRevoked => true
  | _, _ => false

/-- The grounds of čl. 161 st. 1. A temporary withdrawal is not counted as losing the licence. -/
def endGround : Event → Bool
  | .otherEmployment => true
  | .licenceRevoked => true
  | .licenceExpired => true
  | .judgmentSevere => true
  | .deathIncapacityOrPremises => true
  | _ => false

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о здравственој заштити Тузланског кантона",
    gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article }

/-- čl. 159 st. 2 with st. 1, 4 and 5 (quoted above). Conditions encoded: a private practitioner (the situation type) without
a contract with the fund, a ground of st. 2, a request in time. Allowed: keeping the right without working. -/
def suspension (r : Reading) : Norm Practitioner Standing :=
  { source := src "čl. 159 st. 2",
    enacted := 20250821,
    scope := fun p => suspensionGround r p.event = true ∧ p.fundContract = false ∧ p.requested = true,
    deontic := .permission fun _ c => c.keepsRight = true ∧ c.works = false }

/-- čl. 161 st. 1 (quoted above). Conditions encoded: a person with an approval for private practice (the situation type) and
a ground of items а) to х); the exception inside item ф) is in `endGround` (`publicOffice` is no ground). Compliant: the
right is not kept. -/
def endOfRight : Norm Practitioner Standing :=
  { source := src "čl. 161 st. 1",
    enacted := 20250821,
    scope := fun p => endGround p.event = true,
    deontic := .duty fun _ c => c.keepsRight = false }

/-- Witness: the chamber revokes the licence of a private doctor without a contract with the fund, who asks in time for the
suspension of the practice. -/
def witness : Practitioner := { event := .licenceRevoked, fundContract := false, requested := true }

theorem collide : Collide (suspension .revocation) endOfRight witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨⟨true, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (show true = false from h)⟩⟩

/-- Čl. 159 lets the witness keep the practice, suspended, and resume it within four years; čl. 161 ends his right the moment
the licence is lost. The two rules are in one act and their conditions cross (an illness only suspends, an expired licence only
ends), so no reconciling rule decides. Rests on the two readings stated above. -/
theorem conflict : GenuineConflict (suspension .revocation) endOfRight := by
  refine ⟨witness, collide, unsettled_within_act_of_incomparable rfl ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact not_moreSpecific_of (t := ⟨.illness, false, true⟩) ⟨rfl, rfl, rfl⟩
      (fun h => Bool.noConfusion (show false = true from h))
  · exact not_moreSpecific_of (t := ⟨.licenceExpired, false, true⟩) rfl
      (fun h => Bool.noConfusion (show false = true from h.1))

/-- If čl. 159 means only a temporary withdrawal, no loss, revocation or withdrawal of a licence is under both rules. -/
theorem no_collision_temporaryOnly (p : Practitioner)
    (h : p.event = .licenceRevoked ∨ p.event = .licenceExpired ∨ p.event = .licenceWithdrawnTemporarily) :
    ¬ Collide (suspension .temporaryOnly) endOfRight p := by
  intro ⟨⟨⟨hs, _⟩, _⟩, ⟨he, _⟩, _⟩
  have he' : endGround p.event = true := he
  rcases h with h | h | h
  · rw [h] at hs; exact Bool.noConfusion hs
  · rw [h] at hs; exact Bool.noConfusion hs
  · rw [h] at he'; exact Bool.noConfusion he'

/-- The licence ground of čl. 159 st. 2 alone: the chamber revoked the licence. -/
def suspensionOnRevocation : Norm Practitioner Standing :=
  { suspension .revocation with
    scope := fun p => p.event = .licenceRevoked ∧ p.fundContract = false ∧ p.requested = true }

/-- Item д) of čl. 161 st. 1 alone: the licence is lost, by revocation or by expiry. -/
def endOnLicenceLoss : Norm Practitioner Standing :=
  { endOfRight with scope := fun p => p.event = .licenceRevoked ∨ p.event = .licenceExpired }

/-- The doubt, proved: compared ground by ground, with expiry counted as a loss, the permission is the narrower rule and
*lex specialis* settles the pair for the suspension. -/
theorem settled_ground_by_ground : Settled suspensionOnRevocation endOnLicenceLoss :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h.1, ⟨.licenceExpired, false, true⟩, Or.inr rfl, fun h => Event.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0678
