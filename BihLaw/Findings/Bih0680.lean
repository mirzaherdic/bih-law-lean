import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0680: governing board of a municipal health institution when the municipal head proposes no members within 30 days of the end of the mandate: appointed by the council on the proposal of its own commission (TK Zakon o zdravstvenoj zaštiti čl. 60 st. 8) vs appointed by the municipal council on the municipal head's proposal (FBiH Zakon o zdravstvenoj zaštiti čl. 64 st. 8)

Formalized in MH-739. Закон о здравственој заштити Тузланског кантона (Službene novine Tuzlanskog kantona 12/25, 2/26;
12/25 with 2/26 applied in `corpus/`, which does not touch čl. 60; in force 21 August 2025, čl. 223). Zakon o
zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13; 75/13 replaces only čl. 53).

Why both texts govern the case.
* The federal law governs health care in the whole Federation (čl. 1). Čl. 64 st. 5 and 8 are written for the board of an
  institution 'u svojini opštine', whose founder is the municipal council (čl. 54 st. 3).
* The cantonal law governs health care in Tuzlanski kanton (čl. 1); its čl. 60 st. 4 and 8 are written for the board of an
  institution owned by a unit of local self-government (JLS). The first sentence of st. 8 repeats the federal rule; the
  second adds the case of a head who does not propose.

The reading of 'na prijedlog opštinskog načelnika' (`Reading`).
* `condition` (taken): the proposal is a condition of the council's appointment, whoever else proposes. Čl. 64 st. 6 to 8
  give for each owner one appointing body and one proposer; two organs must concur. The federal law writes a substitute
  for an organ that does not act where it wants one, in the same chapter: čl. 69 st. 3 (the minister, when the board does
  not dismiss the director within 30 days) and čl. 67 st. 1 (an acting director after 60 days). It writes none here.
* `gap`: the federal law regulates only an appointment after the head has proposed, and is silent on a head who does not.
  Then nothing collides while the head is silent (`no_collision_gap`): the cantonal sentence fills the gap. The finding
  depends on the first reading.

Other provisions read.
* Federal čl. 64 st. 17 sends the 'način izbora, opoziva i mandat' of members to the regulations on institutions 'ako ovim
  zakonom nije drugačije određeno'; who appoints on whose proposal is determined by st. 8 itself. The cantonal health law
  is no regulation on institutions either. The decree on institutions (Službeni list RBiH 6/92, 8/93, 13/94; added to
  `corpus/` after MH-739, read in MH-1107) has the municipality's executive body appoint the board of a public
  institution in the founder's name (čl. 25 st. 3); st. 8 determines otherwise, and the decree gives the council's
  commission no part either.
* Federal čl. 64 st. 16 and cantonal čl. 60 st. 15 refer to the law on ministerial, governmental and other appointments
  (applies to municipalities, its čl. 1 st. 2): its selection commission reviews applications and recommends a ranking to
  the responsible public official (čl. 9, 10, 12); it names no substitute for the municipal head's proposal.
* The end of cantonal st. 8 ('приједлог министра здравства Кантона и здравствене установе обавезујући за вијећа ЈЛС')
  concerns the members who represent the ministry and the staff; not modelled.

Why no reconciling rule decides. Two legal orders (`unsettled_of_order_ne`); neither article defers to the other's law.
Health is a competence shared by the Federation and the cantons (FBiH Constitution čl. III.2 tač. b); no priority clause
of the Constitution is encoded, as in BIH-0460.

Modelling choices.
* Conduct: what the council does, `none` (no appointment) or an appointment with its proposer. The federal norm does not
  oblige the council to appoint: it is a duty on any appointment made. The cantonal 'ће извршити именовање … на приједлог
  Комисије' is a duty to appoint on that proposal. Both are duties, so the kind is `duty_conflict`.
* The federal text says 'opština'; a city ('grad') is left out of the model. The witness is a municipality.
-/

namespace BihLaw.Findings.Bih0680

open BihLaw

/-- Who owns the health institution (cantonal čl. 60 st. 2–4, federal čl. 64 st. 2–5). -/
inductive Owner where
  | cantonAndFederation
  | canton
  | municipality
  deriving DecidableEq, Repr

/-- The governing board of a health institution in Tuzlanski kanton to be appointed. -/
structure Case where
  owner : Owner
  /-- The mandate of the board has expired. -/
  mandateExpired : Bool
  /-- The municipal head sent the council a proposal within 30 days of the end of the mandate. -/
  proposedWithin30Days : Bool
  /-- The head sent a proposal after the 30 days, before any appointment. -/
  proposedLater : Bool
  deriving Repr

/-- The head has made a proposal, in time or late. -/
def Case.headProposed (s : Case) : Prop := s.proposedWithin30Days = true ∨ s.proposedLater = true

inductive Body where
  | municipalCouncil
  | other
  deriving DecidableEq, Repr

inductive Proposer where
  | municipalHead
  /-- 'Комисија за избор и именовања општинског/градског вијећа'. -/
  | councilCommission
  deriving DecidableEq, Repr

/-- An appointment of the board's members. -/
structure Appointment where
  appointedBy : Body
  onProposalOf : Proposer
  deriving DecidableEq, Repr

/-- Two readings of federal 'na prijedlog opštinskog načelnika'. -/
inductive Reading where
  /-- The head's proposal is a condition of every appointment. -/
  | condition
  /-- The provision regulates only the case in which the head has proposed. -/
  | gap
  deriving DecidableEq, Repr

/-- Cantonal law čl. 60 st. 8, second sentence: "Уколико начелник/градоначелник не достави приједлог општинском/градском
вијећу у року од 30 дана од истека мандата управног одбора, оснивач општинско/градско вијеће ће извршити именовање
чланова управног одбора на приједлог Комисије за избор и именовања општинског/градског вијећа, …"

Conditions encoded: an institution of st. 4 (owned by a municipality); the mandate has expired; no proposal of the head
within 30 days. Compliant: the council appoints on its commission's proposal. -/
def cantonal : Norm Case (Option Appointment) :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law,
        act := "Закон о здравственој заштити Тузланског кантона",
        gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article := "čl. 60 st. 8" }
    scope := fun s => s.owner = .municipality ∧ s.mandateExpired = true ∧ s.proposedWithin30Days = false
    deontic := .duty fun _ c => c = some ⟨.municipalCouncil, .councilCommission⟩ }

/-- Federal law čl. 64 st. 8: "Predsjednika i članove upravnog odbora zdravstvene ustanove iz stava 5. ovog člana imenuje
i razrješava opštinsko vijeće, na prijedlog opštinskog načelnika." (st. 5: 'zdravstvene ustanove u svojini opštine').

Conditions encoded: an institution owned by a municipality; on the reading `gap` also that the head has proposed.
Compliant: any appointment is made by the council on a proposal the head has made. -/
def federal (r : Reading) : Norm Case (Option Appointment) :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 64 st. 8" }
    scope := fun s => s.owner = .municipality ∧ (r = .gap → s.headProposed)
    deontic := .duty fun s c => ∀ a, c = some a →
      a.appointedBy = .municipalCouncil ∧ a.onProposalOf = .municipalHead ∧ s.headProposed }

/-- Witness: a municipal dom zdravlja; the mandate has expired and the head has proposed no one. -/
def witness : Case :=
  { owner := .municipality, mandateExpired := true, proposedWithin30Days := false, proposedLater := false }

/-- Wherever both govern they clash: the appointment the canton requires is not on the head's proposal. -/
theorem collide_of (r : Reading) (s : Case) (hc : cantonal.scope s) (hf : (federal r).scope s) :
    Collide cantonal (federal r) s :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf,
    fun _ ⟨h1, h2⟩ => Proposer.noConfusion (h2 _ h1).2.1⟩

/-- The witness in words: the mandate of the governing board of a dom zdravlja founded by a municipality of Tuzlanski
kanton expires, and the municipal head sends the council no proposal, within 30 days or later. Cantonal čl. 60 st. 8 then
obliges the council to appoint the members on the proposal of its commission for elections and appointments. Federal
čl. 64 st. 8, read as making the head's proposal a condition, lets the council appoint only on that proposal, which does
not exist. The norms are of two legal orders and neither yields. -/
theorem conflict : GenuineConflict cantonal (federal .condition) :=
  ⟨witness, collide_of _ _ ⟨rfl, rfl, rfl⟩ ⟨rfl, fun h => Reading.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading (the federal law is silent on a head who does not propose) nothing collides while the head has
made no proposal: the cantonal sentence fills the gap. -/
theorem no_collision_gap (s : Case) (h : ¬ s.headProposed) : ¬ Collide cantonal (federal .gap) s :=
  fun ⟨_, ⟨⟨_, hf⟩, _⟩, _⟩ => h (hf rfl)

/-- Control: when the head proposes within 30 days the cantonal sentence does not govern. -/
theorem no_collision_proposed_in_time (r : Reading) (s : Case) (h : s.proposedWithin30Days = true) :
    ¬ Collide cantonal (federal r) s := by
  intro ⟨⟨⟨_, _, hn⟩, _⟩, _⟩
  rw [h] at hn
  exact Bool.noConfusion hn

/-- Control: before the mandate expires the cantonal sentence does not govern. -/
theorem no_collision_mandate_runs (r : Reading) (s : Case) (h : s.mandateExpired = false) :
    ¬ Collide cantonal (federal r) s := by
  intro ⟨⟨⟨_, hm, _⟩, _⟩, _⟩
  rw [h] at hm
  exact Bool.noConfusion hm

end BihLaw.Findings.Bih0680
