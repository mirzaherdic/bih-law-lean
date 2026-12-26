import BihLaw.Defeasible

/-!
# BIH-0415, cross-check (MH-1840)

Second formalization, written without reading `BihLaw.Findings.Bih0415` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1840 and the text in `corpus/`.

**The law** (FBiH Zakon o zdravstvenoj zaštiti, 46/10, 75/13). Čl. 57 st. 1: "Zdravstvena ustanova može obavljati zdravstvenu
djelatnost, ako nadležno ministarstvo zdravstva rješenjem utvrdi da su ispunjeni uslovi propisani zakonom za obavljanje
zdravstvene djelatnosti." Čl. 55 st. 1 lists the conditions ("ako ispunjava uslove propisane ovim zakonom, i to: …"), st. 4 leaves
closer conditions "u pogledu prostora, opreme i kadra" to the federal minister's rulebook, st. 5 adds the radiation rules.
Čl. 56 st. 1: "Prilikom osnivanja zdravstvene ustanove obaveza je osnivača zdravstvene ustanove da priloži mišljenje o opravdanosti
osnivanja zdravstvene ustanove"; the public health institute and the chamber give it (st. 2 to 4). Čl. 58 applies čl. 56 and 57 to
an extension or change of activity. Čl. 59 st. 1: for an institution founded by the Federation, a canton or a municipality, that
also needs the minister's consent.

**The rulebook** (5/20). Čl. 215 st. 2: "Uz zahtjev iz stava (1) ovoga člana podnosi se sljedeća dokumentacija: … f) pozitivno
mišljenje nadležne komore izdato u smislu člana 56. Zakona o zdravstvenoj zaštiti, g) pozitivno mišljenje nadležnog zavoda za javno
zdravstvo izdato u smislu člana 56. Zakona o zdravstvenoj zaštiti, i to samo za javnozdravstvene ustanove". The minister acts "po
prijemu uredno dokumentiranog zahtjeva" (čl. 216 st. 1) and decides "na osnovu podnesenog dokumentiranog zahtjeva" (čl. 217 st. 1).

**Reading: the law's opinion need not be favourable.** Čl. 56 says 'mišljenje', where čl. 162 st. 1 tač. 9 of the same law asks a
private practice for a 'pozitivno mišljenje' of the chamber. An opinion does not bind: the Zakon o upravnom postupku (čl. 202
st. 4) lets the decision be made 'poslije pribavljenog mišljenja', whatever it says. The minister finds whether 'uslovi propisani
zakonom' are met, and a favourable opinion is none of them. If 'mišljenje o opravdanosti' meant one that finds the founding
justified, there would be no conflict.

**What the rulebook may do.** Čl. 55 st. 4 empowers it to set conditions of space, equipment and staff. A favourable opinion is none of
these, so the empowerment is no clause by which the law gives way.

**'Javnozdravstvene ustanove'** in item g can mean public institutions or those doing public health work (čl. 115, 119 of the law).
The proof uses item f, which binds every institution, and so does not depend on it.
-/

namespace BihLaw.Findings.Bih0415CrossCheck

open BihLaw

/-- An opinion on whether the founding, extension or change is justified (čl. 56 st. 1, čl. 58). -/
inductive Opinion where
  | missing
  | favourable
  | unfavourable
  deriving DecidableEq, Repr

/-- Why the institution asks for verification (čl. 57, 58 of the law; čl. 215 st. 2 a, b). -/
inductive Occasion where
  | founding
  | extension
  | change
  deriving DecidableEq, Repr

/-- A health care institution's request to the ministry competent under čl. 57 st. 2 or 3. -/
structure Situation where
  occasion : Occasion
  /-- made after the rulebook entered into force (čl. 220 leaves earlier requests to the old rules) -/
  afterRulebook : Bool
  /-- čl. 55 st. 1 item 1 -/
  staff : Bool
  /-- item 2 -/
  equipment : Bool
  /-- item 3 -/
  premises : Bool
  /-- item 4 -/
  medicines : Bool
  /-- item 5 -/
  safetyStandards : Bool
  /-- item 6 -/
  medicalWaste : Bool
  /-- čl. 55 st. 4: the rulebook's closer conditions of space, equipment and staff -/
  closerConditions : Bool
  /-- čl. 55 st. 5: uses sources of ionizing radiation -/
  radiation : Bool
  /-- čl. 55 st. 5: meets the radiation rules and has the agency's approval -/
  radiationApproved : Bool
  /-- what the law sets for the kind of institution (e.g. čl. 95, 98, 99) -/
  kindConditions : Bool
  /-- founded or co-founded by the Federation, a canton or a municipality (čl. 59 st. 1) -/
  publicFounder : Bool
  /-- the minister's consent under čl. 59 st. 1 -/
  consent : Bool
  /-- 'javnozdravstvena ustanova' (čl. 215 st. 2 g) -/
  publicHealth : Bool
  /-- the chamber's opinion; with several competent chambers (čl. 56 st. 4) `missing` if one is missing, `favourable` only if all are -/
  chamber : Opinion
  /-- the public health institute's opinion -/
  institute : Opinion
  /-- every other document of čl. 215 st. 2 due (a to e, h, i; d only as st. 3 says) is enclosed -/
  otherDocuments : Bool
  deriving DecidableEq, Repr

/-- The minister's decision on the request (čl. 57 of the law, čl. 217 st. 1 of the rulebook). -/
inductive Decision where
  | conditionsMet
  | refused
  deriving DecidableEq, Repr

/-- The conditions the law sets, those it leaves to the rulebook included. -/
def LawfulConditions (s : Situation) : Prop :=
  s.staff = true ∧ s.equipment = true ∧ s.premises = true ∧ s.medicines = true ∧ s.safetyStandards = true ∧
    s.medicalWaste = true ∧ s.closerConditions = true ∧ (s.radiation = true → s.radiationApproved = true) ∧
    s.kindConditions = true

/-- Čl. 57 st. 1 with čl. 55, 56, 58 and 59: where the conditions the law sets are met, both opinions are enclosed (whatever they
say) and, for the extension or change of a public founder's institution, the minister consented, the ministry may find the
conditions met. In force from 10. 8. 2010 (čl. 249, 46/10 of 2. 8. 2010). -/
def law : Norm Situation Decision where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o zdravstvenoj zaštiti"
      gazette := "Službene novine Federacije BiH 46/10, 75/13"
      article := "čl. 57 st. 1" }
  enacted := 20100810
  scope s := LawfulConditions s ∧ s.chamber ≠ .missing ∧ s.institute ≠ .missing ∧
    (s.publicFounder = true → s.occasion ≠ .founding → s.consent = true)
  deontic := .permission fun _ d => d = .conditionsMet

/-- The request is documented as čl. 215 st. 2 asks, items f and g written out. -/
def Documented (s : Situation) : Prop :=
  s.otherDocuments = true ∧ s.chamber = .favourable ∧ (s.publicHealth = true → s.institute = .favourable)

/-- Čl. 215 st. 2 with čl. 216 st. 1, 217 st. 1 and 220: on every request made under the rulebook the minister may find the
conditions met only when it is documented as čl. 215 asks. In force from 30. 1. 2020 (čl. 222). -/
def rulebook : Norm Situation Decision where
  source :=
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama"
      gazette := "Službene novine Federacije BiH 5/20"
      article := "čl. 215 st. 2" }
  enacted := 20200130
  scope s := s.afterRulebook = true
  deontic := .duty fun s d => d = .conditionsMet → Documented s

/-- A private polyclinic being founded: every condition met, every other document enclosed, the institute in favour and the
chamber against. -/
def witness : Situation where
  occasion := .founding
  afterRulebook := true
  staff := true
  equipment := true
  premises := true
  medicines := true
  safetyStandards := true
  medicalWaste := true
  closerConditions := true
  radiation := false
  radiationApproved := false
  kindConditions := true
  publicFounder := false
  consent := false
  publicHealth := false
  chamber := .unfavourable
  institute := .favourable
  otherDocuments := true

/-- The founder of `witness` enclosed the opinions čl. 56 asks for, and every condition of the law is met, so the minister may find
so. Under the rulebook the chamber's unfavourable opinion leaves the request undocumented, and the minister may not. A bylaw against
its law is settled by no reconciling rule. -/
theorem conflict : GenuineConflict law rulebook :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [law, LawfulConditions, witness]),
      Norm.applies_of_no_exceptions rfl rfl,
      .conditionsMet, rfl, fun h => by
        have h' := (h rfl).2.1
        simp [witness] at h'⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- With the other documents enclosed, the two clash only over an opinion that was given and is unfavourable. -/
theorem only_unfavourable {s : Situation} (hl : law.scope s) (hd : s.otherDocuments = true) (hn : ¬ Documented s) :
    s.chamber = .unfavourable ∨ (s.publicHealth = true ∧ s.institute = .unfavourable) := by
  obtain ⟨_, hc, hi, _⟩ := hl
  unfold Documented at hn
  cases h1 : s.chamber <;> cases h2 : s.institute <;> cases h3 : s.publicHealth <;> simp_all

end BihLaw.Findings.Bih0415CrossCheck
