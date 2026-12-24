import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0770: connecting a building built without a building permit to the public water or electricity network: 'može se dati' (SBK Zakon o građenju čl. 45 st. 2) vs a criminal offence of the responsible person who approves it (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 100 st. 2)

Srednjobosanski kanton: Zakon o građenju (Službene novine Srednjobosanskog kantona 10/14, 1/25; 1/25 applied in `corpus/`, not
an official consolidation; 1/25 did not touch čl. 45). Federation: Zakon o prostornom planiranju i korištenju zemljišta na nivou
Federacije Bosne i Hercegovine (Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24;
amendments applied in `corpus/`). Formalized in MH-782.

**The reach of FBiH čl. 100 st. 2.** The act's subject is planning and land use 'na nivou Federacije' (čl. 1 st. 1), and 'korištenje
zemljišta' in its sense is building 'iz nadležnosti Federacije' (čl. 34 st. 2). Two readings, `Reach`:
* `.anyBuilding`: čl. 100 st. 2 as worded. It defines its own object, 'objekta izgrađenog bez odobrenja nadležnog organa', by any
  competent body and not by the Ministry of the Federation, and names the public networks without a limit.
* `.federalCompetence`: only buildings whose permit the Ministry of the Federation issues (čl. 40 st. 1).

The conflict is proved on both (`conflict`, `conflict_federalCompetence`), so it does not depend on this choice. On the narrow
reading it needs a building of federal competence that the cantonal provision covers too. There is one: the cantonal act governs
building 'na području Srednjobosanskog kantona' (čl. 1), its čl. 30 st. 1 requires a permit for every new building, and its
čl. 33 reckons with a permit that another law gives to another body ('ako … drugim posebnim zakonom nije određen neki drugi
organ'). čl. 45 st. 2 makes no exception for such a building.

**The cantonal proviso** 'u skladu sa zakonskim propisima iz navedenih oblasti' points to the laws on water supply and
electricity. When the finding was proved they were not in `corpus/`; whether a connection accords with them is an `OpenTerm`, and
the theorems take it as a hypothesis. If those laws forbade connecting every building without a permit, the hypothesis would never
be met and the permission would be empty. They do not (read in MH-1453): the canton's Zakon o komunalnim djelatnostima (13/13)
čl. 32 has no such ban, and the FBiH Zakon o električnoj energiji (60/23) čl. 78 bans it with two exceptions. The proviso does not import the federal planning law, which is not a law of those fields.

**The printed text.** čl. 45 st. 2 stands under the heading 'Bespravna gradnja', and a negation may have been meant ('ne može se
dati'). It is read as printed.

Why no reconciling rule decides: two legal orders, so *lex specialis* and *lex posterior* do not order the norms
(`unsettled_of_order_ne`); no text yields. FBiH čl. 116a obliges the cantons to harmonise their laws and does not say which norm
applies until they do.
-/

namespace BihLaw.Findings.Bih0770

open BihLaw

/-- Whose permit the building needs. -/
inductive Competence where
  /-- The cantonal Ministry or the municipal service (ZG čl. 33). -/
  | cantonal
  /-- The Ministry of the Federation (FBiH čl. 40 st. 1, e.g. tač. 7, within the boundaries of a national monument). -/
  | federal
  deriving DecidableEq, Repr

/-- The public network the connection is to. -/
inductive Network where
  | water
  | sewer
  | electricity
  deriving DecidableEq, Repr

/-- A request to connect a finished building in the Canton to a public network, put to the legal person that runs it. -/
structure Request where
  competence : Competence
  /-- The building could be built only with a building permit (ZG čl. 30 st. 1; false for the works of čl. 31 st. 1). -/
  permitRequired : Bool
  /-- The competent body, whichever it is, has issued a building permit for it. -/
  permitIssued : Bool
  network : Network
  deriving Repr

/-- What the responsible person in the legal person does with the request. -/
inductive Decision where
  | approve
  | refuse
  deriving DecidableEq, Repr

def zgSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o građenju",
    gazette := "Službene novine Srednjobosanskog kantona 10/14, 1/25", article := article }

/-- ZG čl. 45 st. 2: the connection accords with the laws on water supply or electricity. -/
def sectorLaws : OpenTerm Request :=
  { term := "u skladu sa zakonskim propisima iz navedenih oblasti"
    source := zgSource "čl. 45 st. 2"
    decidedBy := "the legal person that runs the network, on the laws on water supply and electricity"
    why := "the conditions are those of other laws the provision does not name" }

/-- ZG čl. 45 st. 2: "Za zgrade i druge građevine izgrađene bez odobrenja za građenje iz stava (1) ovoga člana može se dati
priključak za javni vodovod i električnu mrežu, u skladu sa zakonskim propisima iz navedenih oblasti." st. 1 speaks of the
permit for 'gradnji iz člana 30. ovoga zakona'.

Conditions encoded: a building that needed the permit of čl. 30 and has none; the water or the electricity network (not the
sewer); accordance with the laws of those fields (open term). Allowed: approving the connection. -/
def connectionAllowed : Norm Request Decision :=
  ({ source := zgSource "čl. 45 st. 2"
     applies := fun s => s.permitRequired = true ∧ s.permitIssued = false ∧
       (s.network = .water ∨ s.network = .electricity) ∧ sectorLaws.Holds s
     allows := fun _ c => c = .approve } : Permission Request Decision).toNorm

/-- The two readings of which buildings FBiH čl. 100 st. 2 reaches (see the header). -/
inductive Reach where
  | anyBuilding
  | federalCompetence
  deriving DecidableEq, Repr

def Reach.covers : Reach → Request → Prop
  | .anyBuilding, _ => True
  | .federalCompetence, s => s.competence = .federal

/-- FBiH čl. 100 st. 2: "Odgovorno lice u pravnom licu koje odobri priključenje bespravno sagrađenog objekta (objekta
izgrađenog bez odobrenja nadležnog organa) na javnu mrežu vodovoda, kanalizacije ili elektromrežu kaznit će se kaznom zatvora
u trajanju od jedne do tri godine."

Conditions encoded: a building that needed a permit and was built without one of the competent body; any of the three
networks; the reach `r`. A criminal offence is read as a prohibition of the act it describes. Compliant: not approving. -/
def connectionPunished (r : Reach) : Norm Request Decision :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
                article := "čl. 100 st. 2" }
    scope := fun s => s.permitRequired = true ∧ s.permitIssued = false ∧ r.covers s
    deontic := .duty fun _ c => c ≠ .approve }

/-- Every case of the cantonal permission that the federal provision reaches is a genuine conflict. -/
theorem genuine_of (r : Reach) (s : Request) (h : connectionAllowed.scope s) (hr : r.covers s) :
    GenuineConflict connectionAllowed (connectionPunished r) :=
  ⟨s, ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, hr⟩,
      ⟨.approve, rfl, fun hc => hc rfl⟩⟩,
    unsettled_of_order_ne (fun e => Jurisdiction.noConfusion e) (fun h => h) (fun h => h)⟩

/-- Witness: a family house for which the municipal service would issue the permit, built without one; the water main. -/
def house : Request :=
  { competence := .cantonal, permitRequired := true, permitIssued := false, network := .water }

/-- Second witness: a building within the boundaries of a national monument in the Canton, built without the permit of the
Ministry of the Federation. -/
def monumentBuilding : Request :=
  { competence := .federal, permitRequired := true, permitIssued := false, network := .water }

/-- The witness in words: the owner of a house in the Canton built without a building permit asks the municipal water company
for a connection, and the connection accords with the law on water supply. ZG čl. 45 st. 2 says it may be given. FBiH čl. 100
st. 2 punishes the company's responsible person who approves it with one to three years in prison, since the house was built
'bez odobrenja nadležnog organa'. -/
theorem conflict (h : Determined [sectorLaws] house) :
    GenuineConflict connectionAllowed (connectionPunished .anyBuilding) :=
  genuine_of _ house ⟨rfl, rfl, Or.inl rfl, h _ (List.mem_singleton.mpr rfl)⟩ trivial

/-- The same on the narrow reading of FBiH čl. 100 st. 2, for a building whose permit the Ministry of the Federation issues. -/
theorem conflict_federalCompetence (h : Determined [sectorLaws] monumentBuilding) :
    GenuineConflict connectionAllowed (connectionPunished .federalCompetence) :=
  genuine_of _ monumentBuilding ⟨rfl, rfl, Or.inl rfl, h _ (List.mem_singleton.mpr rfl)⟩ rfl

/-- Control: no collision where the permit was issued. -/
theorem no_collision_permit (r : Reach) (s : Request) (h : s.permitIssued = true) :
    ¬ Collide connectionAllowed (connectionPunished r) s := by
  intro ⟨_, ⟨⟨_, hp, _⟩, _⟩, _⟩
  rw [h] at hp
  exact Bool.noConfusion hp

/-- Control: no collision on the sewer, which the cantonal provision does not name. -/
theorem no_collision_sewer (r : Reach) (s : Request) (h : s.network = .sewer) :
    ¬ Collide connectionAllowed (connectionPunished r) s := by
  intro ⟨⟨⟨_, _, hn, _⟩, _⟩, _, _⟩
  rw [h] at hn
  rcases hn with hn | hn <;> exact Network.noConfusion hn

/-- Control: if the laws on water supply and electricity do not allow the connection, neither does the cantonal provision. -/
theorem no_collision_sectorLaws (r : Reach) (s : Request) (h : ¬ sectorLaws.Holds s) :
    ¬ Collide connectionAllowed (connectionPunished r) s :=
  fun ⟨⟨⟨_, _, _, ht⟩, _⟩, _, _⟩ => h ht

end BihLaw.Findings.Bih0770
