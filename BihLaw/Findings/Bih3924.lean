import BihLaw.Defeasible

/-!
# BIH-3924 (rejected): a Brčko registration application that is not corrected within 15 days: refused (Zakon o registraciji poslovnih subjekata čl. 56 st. 3) vs dismissed (čl. 84 st. 2)

Zakon o registraciji poslovnih subjekata u Brčko distriktu Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 11/20. Formalized in MH-2603. The FBiH twin is BIH-3904.

* čl. 56 st. 2: 'Ako prijava za upis u Registar sadrži zahtjev koji ne odgovara zakonom propisanim uslovima ili ako isprava koja se prilaže uz prijavu ne sadrži sve podatke koji se upisuju u Registar ili ako u pogledu sadržaja ne odgovara sadržaju propisanom zakonom ili ako nije donesena u postupku
  propisanom zakonom, sud će pozvati podnosioca prijave i zaključkom naložiti da izvrši neophodne ispravke u roku od 15 dana.' St. 3: otherwise 'sud će odbiti prijavu za upis u Registar'.
* čl. 84 st. 2: 'Ukoliko nadležni registarski sud utvrdi da nisu ispunjeni svi formalni i materijalni uslovi za upis u sudski registar, pozvat će predlagača da u roku od 15 dana, otkloni uočene nedostatke, a ukoliko predlagač ne postupi u navedenom roku donijet će rješenje o odbacivanju prijave.'
* čl. 55 st. 2: the formal conditions are 'da je prijavu podnijela ovlaštena osoba, da je prijava predata na propisanom obrascu i da ju je potpisao podnosilac, da su uz prijavu priložene sve propisane isprave, da su isprave donesene u propisanom postupku odnosno da imaju propisani sadržaj, te … drugi
  formalni uslovi'. St. 3: the material condition is that the request agrees with this and other laws and with the general acts.
* čl. 61 st. 5 tells refusing a request from dismissing an application ('odbija zahtjev ili odbacuje prijava').

**Čl. 56 is the special rule.** It lists four defects, of the request and of what the documents say or how they were made. Each is a want of a condition of čl. 55, so a case of čl. 84 st. 2 too. Čl. 84 st. 2 also covers the application of a person without authority, on the wrong form, unsigned or without a
document. So čl. 56 prevails for its defects (`settled`), and čl. 84 st. 2 keeps the others.

**Readings not taken.** If the first defect, 'zahtjev koji ne odgovara zakonom propisanim uslovima', took in every condition, both rules would have the same cases and the conflict would be genuine (`conflict_if_same_cases`); but čl. 55 keeps the request (st. 3) apart from the application and its
documents (st. 2), and the other three defects of čl. 56 would then be empty words. If both words only meant that nothing is entered, nothing would collide (`no_collision_if_one_outcome`).
-/

namespace BihLaw.Findings.Bih3924

open BihLaw

/-- What is wanting in an application, still so after the 15 days the court gave. -/
inductive Want where
  /-- the request does not meet the legal conditions -/
  | request
  /-- a document lacks data to be entered -/
  | missingData
  /-- a document lacks the content the law prescribes -/
  | content
  /-- a document was not made in the prescribed procedure -/
  | procedure
  /-- the applicant has no authority -/
  | authority
  /-- wrong form, or unsigned -/
  | form
  /-- a prescribed document is not attached -/
  | attachment
  /-- another formal condition of this or another law -/
  | other
  deriving DecidableEq

/-- The four defects of čl. 56 st. 2. -/
def Want.Listed : Want → Prop
  | .request | .missingData | .content | .procedure => True
  | _ => False

inductive Outcome where
  /-- 'odbiti' -/
  | refused
  /-- 'odbacivanje' -/
  | dismissed
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o registraciji poslovnih subjekata u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 11/20", article }

/-- Čl. 56 st. 2, 3. Condition: one of the four listed defects, not removed in 15 days. Compliant: refusal. -/
def refuse : Norm Want Outcome :=
  { source := src "čl. 56 st. 2, 3", scope := Want.Listed, deontic := .duty fun _ c => c = .refused }

/-- Čl. 84 st. 2. Condition: any formal or material condition not met, the defect not removed in 15 days. Compliant: dismissal. -/
def dismiss : Norm Want Outcome :=
  { source := src "čl. 84 st. 2", scope := fun _ => True, deontic := .duty fun _ c => c = .dismissed }

/-- Side by side the two texts collide in every case of čl. 56. -/
theorem literal_collision (s : Want) (h : s.Listed) : Collide refuse dismiss s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, fun _ hc => Outcome.noConfusion (hc.1.symm.trans hc.2)⟩

theorem narrower : MoreSpecific refuse dismiss :=
  ⟨fun _ _ => trivial, .authority, trivial, id⟩

/-- The rejection: čl. 56 prevails for the defects it lists, as the special rule of the same act. -/
theorem settled : Settled refuse dismiss :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict refuse dismiss :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Controls -/

/-- The reading not taken: the first defect of čl. 56 st. 2 takes in every condition for the entry. -/
def refuseAll : Norm Want Outcome := { refuse with scope := fun _ => True }

theorem conflict_if_same_cases : GenuineConflict refuseAll dismiss :=
  ⟨.content,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, fun _ hc => Outcome.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading not taken: both words only mean that the entry is not made. -/
def refuseLoose : Norm Want Outcome := { refuse with deontic := .duty fun _ _ => True }

theorem no_collision_if_one_outcome (s : Want) : ¬ Collide refuseLoose dismiss s :=
  fun h => h.2.2 .dismissed ⟨trivial, rfl⟩

end BihLaw.Findings.Bih3924
