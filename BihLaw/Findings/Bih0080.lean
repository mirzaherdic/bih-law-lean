import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0080: Brčko concessions other than those of čl. 18 st. 2: the appeal deadline is 15 days from service of the award decision (čl. 29 st. 1) vs legal protection under the procurement rules by value class and procedure (čl. 46 st. 2), whose deadline is ten days (ZJN čl. 101 st. 1 tač. d); čl. 46 st. 3 settles it for those of čl. 18 st. 2

Zakon o koncesijama u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 39/25,
the law as adopted; the Assembly's register) and the state Zakon o javnim nabavkama (Službeni glasnik BiH
39/14, 59/22, 50/24; the corpus's consolidation) that its čl. 46 refers to. Formalized in MH-315.

Čl. 29 st. 1: 'Ugovor o koncesiji ne smije se zaključiti prije isteka roka za žalbu, koji iznosi 15 dana od
dana dostave odluke o davanju koncesije svakom ponuđaču.' Čl. 46 st. 2: 'Pravna zaštita u postupku
davanja koncesije uređena ovim zakonom provodi se u skladu s pravilima propisa kojima se uređuju javne
nabavke, u smislu vrijednosnih razreda i primijenjenog postupka.' St. 3: 'Pravna zaštita u postupku
davanja koncesija iz člana 18 stava 2 ovog zakona provodi se u skladu s pravilima propisa kojima se
uređuju javne nabavke, a koji se odnose na otvoreni postupak.' Those rules give ten days from receipt of
the decision on the selection of the most favourable tenderer (ZJN čl. 101 st. 1 tač. d), five in the
competitive request (st. 5 tač. c), and no appeal in the direct agreement (st. 6); a late appeal is
rejected (čl. 100 st. 1–2).

Modelling choices.
* Situation: a tenderer's appeal against the decision awarding a concession (čl. 2 tač. h, čl. 25 st. 4),
  in a procedure with tenders that this law governs (begun after it entered into force, čl. 64 st. 1; not
  excluded by čl. 6). Both norms carry these conditions alike, so they are in the situation type. The
  concession's kind (čl. 3 st. 2), estimated value, whether a sectoral body initiated it for an activity
  of čl. 18 st. 3, and the procurement procedure its value class and procedure correspond to (čl. 46
  st. 2 'u smislu vrijednosnih razreda i primijenjenog postupka') are fields.
* Conduct: the appeal deadline, in days from service of the decision on the tenderer, that the bodies
  deciding the appeal apply when they ask whether it is timely (the grantor first, ZJN čl. 100 st. 1–2
  applied to it; the Apelaciona komisija, čl. 46 st. 1); `none` where no appeal is admissible at all.
  'Dostava' to the tenderer (čl. 29 st. 1) and its 'prijem' (ZJN čl. 101 st. 1 tač. d) are the same day.
* Čl. 29 st. 1 and čl. 46 st. 2 both cover every award decision of this law: same act, same scope, no
  clause on priority (`unsettled_within_act`). The ZJN deadline differs by procedure, but none is 15 days,
  so the two collide in every situation (`collide_whenever`); the procedure is content, not scope.
* Čl. 46 st. 3 covers only the concessions of čl. 18 st. 2 (public works; public services of 250 000 KM or
  more; not those a sectoral body initiates, st. 3), a strict part of čl. 29 st. 1's: for them it is the
  special rule and settles the collision in favour of ten days (`settled_art18st2`). The genuine conflict
  is therefore in the other concessions: public services below 250 000 KM, concessions for the commercial
  use of a public or other good, and sectoral concessions.
* Čl. 3 st. 9 ('Na pitanja koja nisu uređena ovim zakonom na odgovarajući način se primjenjuju propisi
  kojima se uređuju javne nabavke') is a general subsidiarity clause; čl. 46 st. 2 refers expressly and
  without such a reservation, so no `yields` is set on it. A reader who extends čl. 3 st. 9 to every
  reference of the law would read čl. 29 st. 1 as prevailing (see the finding's explanation).
-/

namespace BihLaw.Findings.Bih0080

/-- The kind of concession, čl. 3 st. 2. -/
inductive Kind where
  /-- Commercial use of a public or other good (tač. a). -/
  | good
  /-- Public works (tač. b). -/
  | works
  /-- Public services (tač. c). -/
  | services
  deriving Repr, DecidableEq

/-- The procurement procedure whose rules on legal protection apply, as far as ZJN čl. 101 sets their
appeal deadlines. -/
inductive Procedure where
  /-- Open, restricted, negotiated with notice, competitive dialogue (čl. 101 st. 1). -/
  | general
  /-- Competitive request for tenders (čl. 101 st. 5). -/
  | competitiveRequest
  /-- Direct agreement (čl. 101 st. 6: no appeal). -/
  | directAgreement
  deriving Repr, DecidableEq

/-- A tenderer's appeal against the decision awarding a concession, in a procedure with tenders governed
by the Brčko Zakon o koncesijama. -/
structure Award where
  kind : Kind
  /-- The concession's estimated value, KM (čl. 20 st. 2 tač. b). -/
  value : Nat
  /-- Initiated by a sectoral body for an activity listed in čl. 18 st. 3. -/
  sectoral : Bool
  /-- The procurement procedure the concession's value class and procedure correspond to (čl. 46 st. 2). -/
  procedure : Procedure
  deriving Repr

/-- The concessions of čl. 18 st. 2: "Na postupak davanja koncesije za javne usluge procijenjene
vrijednosti jednake ili veće od 250.000,00 KM, te koncesije za javne radove, …", less those of st. 3:
"Postupak davanja koncesije iz stava 2 ne primjenjuje se na koncesije koje inicira sektorski organ …". -/
def art18st2 (a : Award) : Prop :=
  a.sectoral = false ∧ (a.kind = .works ∨ (a.kind = .services ∧ 250000 ≤ a.value))

instance (a : Award) : Decidable (art18st2 a) := by unfold art18st2; exact inferInstance

/-- ZJN čl. 101: the deadline for an appeal against the decision on the selection of the most
favourable tenderer, by procedure. St. 1 tač. d: "u roku od deset dana od prijema … odluke o izboru
najpovoljnijeg ponuđača"; st. 5 tač. c: five days "od … prijema odluke o izboru najpovoljnijeg
ponuđača"; st. 6: "U postupku direktnog sporazuma žalba nije dopuštena." -/
def zjnDeadline : Procedure → Option Nat
  | .general => some 10
  | .competitiveRequest => some 5
  | .directAgreement => none

def act : String := "Zakon o koncesijama u Brčko distriktu Bosne i Hercegovine"

def lawSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act, gazette := "Službeni glasnik Brčko distrikta BiH 39/25",
    article }

/-- Brčko Zakon o koncesijama čl. 29 st. 1: "Ugovor o koncesiji ne smije se zaključiti prije isteka roka
za žalbu, koji iznosi 15 dana od dana dostave odluke o davanju koncesije svakom ponuđaču."

Conditions encoded: an appeal by a tenderer against the decision awarding a concession under this law
(the situation type); no further condition. Compliant: a deadline of 15 days from service. -/
def fifteenDays : Norm Award (Option Nat) :=
  { source := lawSource "čl. 29 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ d => d = some 15 }

/-- Brčko Zakon o koncesijama čl. 46 st. 2: "Pravna zaštita u postupku davanja koncesije uređena ovim
zakonom provodi se u skladu s pravilima propisa kojima se uređuju javne nabavke, u smislu vrijednosnih
razreda i primijenjenog postupka.", with ZJN čl. 101 st. 1 tač. d, st. 5 tač. c and st. 6 (`zjnDeadline`).

Conditions encoded: an appeal in a concession award procedure governed by this law (the situation type);
no further condition. Compliant: the deadline the procurement rules give for the procedure the
concession's value class and procedure correspond to. -/
def procurementRules : Norm Award (Option Nat) :=
  { source := lawSource "čl. 46 st. 2"
    scope := fun _ => True
    deontic := .duty fun a d => d = zjnDeadline a.procedure }

/-- Brčko Zakon o koncesijama čl. 46 st. 3: "Pravna zaštita u postupku davanja koncesija iz člana 18
stava 2 ovog zakona provodi se u skladu s pravilima propisa kojima se uređuju javne nabavke, a koji se
odnose na otvoreni postupak.", with ZJN čl. 101 st. 1 tač. d ("u roku od deset dana od prijema … odluke o
izboru najpovoljnijeg ponuđača").

Conditions encoded: a concession of čl. 18 st. 2 (`art18st2`). Compliant: ten days. -/
def openProcedureRules : Norm Award (Option Nat) :=
  { source := lawSource "čl. 46 st. 3"
    scope := art18st2
    deontic := .duty fun _ d => d = some 10 }

/-- Witness: a concession for public services of an estimated 100 000 KM, not sectoral. Its value class
is that of the open procedure and the others of ZJN čl. 101 st. 1 (services of 50 000 KM or more and
below 250 000 KM, ZJN čl. 14 st. 1, 4), and it is not a concession of čl. 18 st. 2 (below 250 000 KM). -/
def witness : Award := { kind := .services, value := 100000, sectoral := false, procedure := .general }

theorem witness_not_art18st2 : ¬ art18st2 witness := by decide

/-- In every award of this law the two collide: no procedure has a 15-day deadline. -/
theorem collide_whenever (a : Award) : Collide fifteenDays procurementRules a :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun d ⟨h15, hz⟩ => by
      subst h15
      cases hp : a.procedure <;> simp [hp, zjnDeadline] at hz⟩

/-- The witness in words: the Government awards a concession for public services of an estimated
100 000 KM; a tenderer whose tender was not chosen is served the award decision and appeals on day 12.
Čl. 29 st. 1 says the appeal deadline 'iznosi 15 dana od dana dostave', so the appeal is timely. Čl. 46
st. 2 sends legal protection to the procurement rules for the value class and procedure, here those of
ZJN čl. 101 st. 1 tač. d: ten days, so the appeal is late and must be rejected (ZJN čl. 100 st. 2). No
deadline is both 15 and 10 days. Two paragraphs of one act with the same conditions and no clause on
priority: the collision is genuine. -/
theorem conflict : GenuineConflict fifteenDays procurementRules :=
  ⟨witness, collide_whenever witness,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- What it means for the appellant: an appeal on day 12 is within 15 days and outside ten. -/
theorem appeal_on_day_12 : 12 ≤ 15 ∧ ∀ d, zjnDeadline witness.procedure = some d → d < 12 := by
  refine ⟨by decide, fun d h => ?_⟩
  simp [witness, zjnDeadline] at h
  omega

/-- For the concessions of čl. 18 st. 2, čl. 46 st. 3 is the narrower norm (public works and public
services of 250 000 KM or more, not sectoral, against every concession) and no clause orders the two
otherwise: *lex specialis* settles the collision in favour of ten days. -/
theorem settled_art18st2 : Settled openProcedureRules fifteenDays :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨witness, trivial, witness_not_art18st2⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So no concession of čl. 18 st. 2 is a genuine conflict between čl. 29 st. 1 and čl. 46 st. 3. -/
theorem not_genuine_art18st2 (a : Award) : ¬ GenuineConflictAt fifteenDays openProcedureRules a :=
  not_genuine_of_settled (Or.inr settled_art18st2)

/-- The two do collide there: a public works concession of 1 000 000 KM. -/
theorem collide_art18st2 :
    Collide fifteenDays openProcedureRules
      { kind := .works, value := 1000000, sectoral := false, procedure := .general } :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl (show art18st2 _ by decide),
    fun d ⟨h15, h10⟩ => by rw [h15] at h10; exact absurd (Option.some.inj h10) (by decide)⟩

end BihLaw.Findings.Bih0080
