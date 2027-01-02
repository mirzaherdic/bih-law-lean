import BihLaw.Defeasible

/-!
# BIH-4298: child of a fallen soldier after the family benefit: every right of a family member (čl. 3 st. 2) vs only the listed rights (čl. 46 st. 3), Unsko-sanski kanton

Law: Zakon o dopunskim pravima branilaca i članova njihovih porodica (Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23,
15/25, 13/26), consolidated by the project, not an official text. Formalized in MH-3740.

Proved on a reading the text leaves open. Čl. 3 st. 2 was inserted by 27/23, which in the same law added items a) and š) to the list of
čl. 46 st. 3, so neither is later. Both speak of one person: the child whose right to the family benefit has ended.

The readings, each a control:
* 'Na način propisan Zakonom' (čl. 3 st. 2) brings in the list, which is then an exception: nothing collides (`no_collision_if_list_referred_to`).
* The status kept by čl. 3 st. 2 means that čl. 46 st. 1 never reaches the child: nothing collides (`no_collision_if_status_kept`), but
  then st. 3 would have no case.
* Čl. 3 st. 2 compared with čl. 46 st. 1 on everyone who loses a status: it is the narrower rule and prevails (`settled_against_st1_whole`).
* The right to spa treatment compared alone with the list: it prevails (`settled_if_spa_alone`).
No words choose between them.
-/

namespace BihLaw.Findings.Bih4298

/-- A provision of the cantonal law on the supplementary rights of veterans. -/
def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica",
    gazette := "Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23, 15/25, 13/26", article }

/-- Rights of čl. 7 st. 1 whose own article gives them to a person of čl. 3 (čl. 9, 11, 12, 14 and 15, 19, 22 to 24, 27, 29 and 30,
31 to 33, 36, 43). Items k), l) and š) are in the list too; the theorem does not need them. -/
inductive Right where
  | healthCare | sanitaryMaterial | priorityInHealthCare | travelAndTreatmentCosts | spaTreatment
  | employment | scholarship | housing | feeExemption | funeralCosts | legalAid
  deriving DecidableEq, Repr

/-- The rights of čl. 46 st. 3: items a), j), m), n), o), p) among those above. -/
def Right.listed : Right → Bool
  | .healthCare | .employment | .scholarship | .housing | .feeExemption | .funeralCosts => true
  | _ => false

/-- Whose status it is. -/
inductive Holder where
  | childOfFallen
  | otherRelative
  | warInvalid
  deriving DecidableEq, Repr

/-- A claim to one right that rests only on the holder's recognised status ('na osnovu tog priznatog svojstva'), by someone who meets
the right's own conditions (for spa treatment: čl. 19 st. 2 and 5). -/
structure Claim where
  holder : Holder
  /-- The right to the personal or family disability benefit has ended. -/
  benefitEnded : Bool
  right : Right
  deriving Repr

inductive Decision where
  | granted
  | refused
  deriving DecidableEq, Repr

/-- The child whose family benefit has ended. -/
def ChildAfter (s : Claim) : Prop := s.holder = .childOfFallen ∧ s.benefitEnded = true

/-- Čl. 3 st. 2: "Dijete poginulog, umrlog i nestalog branioca i nakon prestanka prava na porodičnu invalidninu ima status člana
porodice poginulog, umrlog, nestalog branioca i ostvaruje prava na način propisan Zakonom." With the article on each right, here
čl. 19 st. 1: "Lice iz člana 2. i 3. ovog Zakona, na način propisan ovim Zakonom, ima pravo na banjsko liječenje …"
`scope` and `es` are parameters for the controls. -/
def familyRights (scope : Claim → Prop) (es : List (Exception Claim)) : Norm Claim Decision :=
  { source := lawSrc "čl. 3 st. 2 i čl. 19 st. 1", scope, exceptions := es, deontic := .permission fun _ c => c = .granted }

def keepsAll : Norm Claim Decision := familyRights ChildAfter []

/-- Čl. 46 st. 3: "Izuzetno od uslova propisanih stavom (1) ovog člana dijete poginulog, umrlog, nestalog branioca, ostvaruje i dalje
prava utvrđena ovim Zakonom, bez obzira na godine života …, i to prava propisana u članu 7. tačka a), j), k), l), m), n), o), p) i š)."
With st. 1, under which the other rights end. -/
def listOnly : Norm Claim Decision :=
  { source := lawSrc "čl. 46 st. 1 i 3", scope := ChildAfter
    deontic := .duty fun s c => c = .granted → s.right.listed = true }

def witness : Claim := ⟨.childOfFallen, true, .spaTreatment⟩

/-- The witness in words: in 2027 an employed person of 33, whose father was killed in 1994, whose family benefit ended with schooling and
who needs spa treatment to continue the treatment of an illness. Under čl. 3 st. 2 they still have the status of a family member, and čl. 19 st. 1
gives spa treatment to every person of čl. 3. Under čl. 46 the rights of the law have ended but for the list, and item i) is not in it. -/
theorem conflict : GenuineConflict keepsAll listOnly :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .granted, rfl,
      fun h => absurd (h rfl) (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- A listed right is granted under both. -/
theorem no_collision_on_listed (s : Claim) (h : s.right.listed = true) : ¬ Collide keepsAll listOnly s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- The list as an exception that 'na način propisan Zakonom' brings into čl. 3 st. 2. -/
def listException : Exception Claim :=
  { source := lawSrc "čl. 46 st. 3", holds := fun s => s.right.listed = false }

theorem no_collision_if_list_referred_to (s : Claim) :
    ¬ Collide (familyRights ChildAfter [listException]) listOnly s := by
  intro ⟨ha, _, _, _, hn⟩
  cases h : s.right.listed with
  | true => exact hn fun _ => h
  | false => exact ha.2 listException (List.Mem.head _) h

/-- Čl. 46 st. 3 as the exception of st. 1. -/
def childKeepsListed : Exception Claim :=
  { source := lawSrc "čl. 46 st. 3", holds := fun s => s.holder = .childOfFallen ∧ s.right.listed = true }

/-- Čl. 46 st. 1: "Prestanak svojstva ratnog vojnog invalida i člana porodice poginulog, umrlog i nestalog branioca (korisnik prava na
ličnu i porodičnu invalidninu) … povlači i prestanak prava utvrđenih ovim Zakonom …"; `ends` says whose status ends. -/
def rightsEnd (ends : Claim → Prop) : Norm Claim Decision :=
  { source := lawSrc "čl. 46 st. 1", scope := ends, exceptions := [childKeepsListed], deontic := .duty fun _ c => c = .refused }

/-- If the child's status never ends, čl. 46 st. 1 does not reach them. -/
theorem no_collision_if_status_kept (s : Claim) :
    ¬ Collide keepsAll (rightsEnd fun s => s.benefitEnded = true ∧ s.holder ≠ .childOfFallen) s :=
  fun hc => hc.2.1.1.2 hc.1.1.1

/-- Against st. 1 on every holder of a status, čl. 3 st. 2 is the narrower rule. -/
theorem settled_against_st1_whole : Settled keepsAll (rightsEnd fun s => s.benefitEnded = true) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, ⟨.warInvalid, true, .spaTreatment⟩, rfl, fun h => absurd h.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The right to spa treatment alone is narrower than the list on all rights. -/
theorem settled_if_spa_alone :
    Settled (familyRights (fun s => ChildAfter s ∧ s.right = .spaTreatment) []) listOnly :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨.childOfFallen, true, .legalAid⟩, ⟨rfl, rfl⟩, fun h => absurd h.2 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4298
