import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0725: maker of a detailed planning document: entrusted without public procurement to another legal person charged by law or by its founding act with making planning documents (ZDK Zakon o prostornom uređenju i građenju čl. 45 st. 2) vs chosen under the public procurement law (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 26 st. 2)

Zeničko-dobojski kanton: Zakon o prostornom uređenju i građenju (Službene novine Zeničko-dobojskog kantona 17/23, 12/26; the
amending law applied in `corpus/`, not an official consolidation; in force since 25 November 2023). Federation: Zakon o
prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine (Službene novine Federacije BiH 2/06,
72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24; amendments applied in `corpus/`). BiH: Zakon o javnim nabavkama
(Službeni glasnik BiH 39/14, 59/22, 50/24; amendments applied in `corpus/`). Formalized in MH-756.

Why FBiH čl. 26 st. 2 reaches a municipal plan: as in BIH-0655. čl. 24 st. 4 names the holder of preparation for a plan 'za
čije je donošenje nadležan kanton ili općina'; čl. 6 st. 2 tač. 3 lists the zoning plan, regulation plans and urban projects;
the Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata (Službene novine Federacije BiH 63/04, 50/07, 84/10)
governs planning documents 'na svim nivoima prostornog planiranja u Federaciji' (čl. 1), has the maker chosen under čl. 26 of
the law (čl. 4) and applies čl. 3–8 to the regulation plan (čl. 62 st. 1).

Why ZDK čl. 45 st. 2 allows entrusting without a procurement. st. 3 sends the choice to the procurement rules only 'ukoliko
nisu ispunjeni uslovi iz stava (1) i (2)'. Where the conditions of st. 2 are met, the holder of preparation 'može … povjeriti'
the making without them; read otherwise, st. 2 would add nothing to st. 3. čl. 21 st. 2–3 say the same of the municipal services.

What 'u skladu sa Zakonom o javnim nabavkama' requires.
* čl. 26 st. 2 cites the law as 'br. 9/04'. That law was replaced by the law of 39/14 (its čl. 124 st. 1, which cites the old one
  as 49/04). The reference is read as one to the procurement law in force.
* That law obliges a contracting authority (čl. 4 st. 1 tač. a: also a municipality) to award public contracts by its procedures
  (čl. 6). A public contract is one 'sa finansijskim interesom' (čl. 2 st. 1 tač. a). The lowest-value award, 'direktni
  sporazum' (čl. 87 st. 3, čl. 90), is one of those procedures.
* It does not apply to a contract with a legal person the authority controls as its own unit (čl. 10c st. 1–4), to
  cooperation between contracting authorities (čl. 10c st. 5), or under the other exclusions (čl. 10, 10a, 10b, 10d–10f), none
  of which names the making of planning documents. Nothing in it excepts a person merely because a law or founding act charges it with the work. In an excepted case, and where no public
  contract is made, entrusting without a procedure accords with the law, so čl. 26 st. 2 is met and there is no conflict.

Why no reconciling rule decides.
* The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them (`unsettled_of_order_ne`).
* Neither text yields. ZDK čl. 41 st. 2 refers the procedure of preparation to the federal decree, but čl. 41 st. 1 has it follow
  'ovim zakonom', and čl. 45 is its special rule on the maker. FBiH čl. 24 st. 4 leaves to cantonal law who the holder of
  preparation is, not how the maker is chosen; čl. 116a obliges the assemblies to harmonise and does not say which norm
  applies until they do.

Modelling choices.
* The situation: a planning document of a city or municipality, or of the Canton, whose making the holder of preparation entrusts to a legal
  person other than the Kantonalni zavod za urbanizam i prostorno uređenje (ZDK čl. 45 st. 1).
* The conduct: whether the maker is chosen by a procedure of the procurement law.
* The parcellation plan is in ZDK čl. 45 st. 2 but is no planning document of FBiH čl. 6 st. 2, so the federal norm does not
  cover it.
* The federal norm covers a legal person registered for making planning documents (čl. 26 st. 1). The witness is registered, so
  the conflict does not rest on čl. 26 st. 2 reaching a person charged by law but not registered.
-/

namespace BihLaw.Findings.Bih0725

open BihLaw

/-- Kinds of planning documents (ZDK čl. 24 st. 1; FBiH čl. 6 st. 2). -/
inductive PlanKind where
  | spatialPlan
  | urbanPlan
  | zoningPlan
  | regulationPlan
  | urbanProject
  /-- Plan parcelacije (ZDK čl. 24 st. 1 tač. c only). -/
  | parcellationPlan
  deriving DecidableEq, Repr

/-- The documents ZDK čl. 45 st. 2 lists: 'zoning plana, regulacionog plana, urbanističkog projekta i plana parcelacije'. -/
def PlanKind.listedInZdk45 : PlanKind → Bool
  | .zoningPlan | .regulationPlan | .urbanProject | .parcellationPlan => true
  | .spatialPlan | .urbanPlan => false

/-- The planning documents of FBiH čl. 6 st. 2. -/
def PlanKind.federal : PlanKind → Bool
  | .parcellationPlan => false
  | _ => true

/-- How the entrusting stands under the Zakon o javnim nabavkama. -/
inductive ContractClass where
  /-- A contract for pecuniary interest with a supplier outside every exclusion below (čl. 2 st. 1 tač. a, čl. 6). -/
  | publicContract
  /-- No contract 'sa finansijskim interesom' (čl. 2 st. 1 tač. a). -/
  | noPecuniaryInterest
  /-- With a legal person the authority controls, alone or jointly, as its own unit (čl. 10c st. 1–4). -/
  | inHouse
  /-- Cooperation only between contracting authorities (čl. 10c st. 5). -/
  | cooperation
  /-- Under another exclusion: international rules (čl. 10), the listed services (čl. 10a, 10b), defence, security and secret
  contracts (čl. 10d–10f). None names the making of planning documents. -/
  | otherExclusion
  deriving DecidableEq, Repr

/-- The entrusting of a planning document's making by its holder of preparation to a legal person other than the Zavod. -/
structure Entrusting where
  kind : PlanKind
  /-- A law or its founding act charges the legal person with making planning documents (ZDK čl. 45 st. 2). -/
  chargedByLawOrFoundingAct : Bool
  /-- The legal person is registered for making planning documents (FBiH čl. 26 st. 1). -/
  registered : Bool
  contract : ContractClass
  deriving Repr

/-- How the holder of preparation chose the maker. -/
structure Choice where
  /-- By one of the procedures of the Zakon o javnim nabavkama, 'direktni sporazum' included. -/
  byProcurementProcedure : Bool
  deriving DecidableEq, Repr

/-- The choice accords with the Zakon o javnim nabavkama: a public contract is awarded by its procedures (čl. 6); elsewhere the
law asks for none. -/
def accordsWithProcurementLaw (s : Entrusting) (c : Choice) : Prop :=
  s.contract = .publicContract → c.byProcurementProcedure = true

/-- ZDK čl. 45 st. 2: "Izuzetno od odredbe stava (1) ovog člana, nosilac pripreme može izradu detaljnog planskog dokumenta
(zoning plana, regulacionog plana, urbanističkog projekta i plana parcelacije) povjeriti i drugim pravnim licima kojima su
zakonom ili odlukom o osnivanju povjereni poslovi izrade planskih dokumenata." st. 3: "Ukoliko nisu ispunjeni uslovi iz stava
(1) i (2) ovog člana, izbor nosioca izrade …, nosilac pripreme može izvršiti u skladu sa propisima koji regulišu javne nabavke …"

Conditions encoded: a document of the list; a legal person, other than the Zavod, charged by law or its founding act with making
planning documents. Allowed: entrusting it the making without a procurement procedure (st. 3 *a contrario*). -/
def entrustDirectly : Norm Entrusting Choice :=
  ({ source := { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
                 act := "Zakon o prostornom uređenju i građenju",
                 gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article := "čl. 45 st. 2" }
     applies := fun s => s.kind.listedInZdk45 = true ∧ s.chargedByLawOrFoundingAct = true
     allows := fun _ c => c.byProcurementProcedure = false } : Permission Entrusting Choice).toNorm

/-- FBiH čl. 26 st. 2: "Izbor nosioca izrade planskog dokumenta izvršit će nosilac pripreme za izradu planskog dokumenta u
skladu sa Zakonom o javnim nabavkama Bosne i Hercegovine («Službeni glasnik BiH», br. 9/04)."

Conditions encoded: a planning document of čl. 6 st. 2; its making entrusted to a legal person registered for it (st. 1).
Compliant: the choice accords with the procurement law. -/
def chooseByProcurement : Norm Entrusting Choice :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
                article := "čl. 26 st. 2" }
    scope := fun s => s.kind.federal = true ∧ s.registered = true
    deontic := .duty accordsWithProcurementLaw }

/-- Witness: a regulation plan, a registered public enterprise charged by its founding act, a public contract. -/
def witness : Entrusting :=
  { kind := .regulationPlan, chargedByLawOrFoundingAct := true, registered := true, contract := .publicContract }

/-- The witness in words: a mayor in the Canton, holder of preparation of a regulation plan (ZDK čl. 43 st. 1), entrusts its
making for a price to a public enterprise for urbanism that another city founded. Its founding act charges it with making
planning documents and it is registered for that. The municipality has no influence on the enterprise, and the contract is a
plain purchase, not cooperation between authorities. ZDK čl. 45 st. 2 allows the mayor to entrust the plan without a
procurement procedure. FBiH čl. 26 st. 2 has the choice made in accordance with the procurement law, which requires one. The
norms are of two legal orders and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict entrustDirectly chooseByProcurement :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨⟨false⟩, rfl, fun h => Bool.noConfusion (h rfl)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the procurement law does not apply to the entrusting (in-house, cooperation, another exclusion, no
pecuniary interest), the federal norm is met without a procedure and there is no collision. -/
theorem no_collision_outside_procurement_law (s : Entrusting) (h : s.contract ≠ .publicContract) :
    ¬ Collide entrustDirectly chooseByProcurement s := by
  intro ⟨_, _, c, _, hn⟩
  exact hn (fun e => absurd e h)

/-- Control: a parcellation plan is no planning document of the federal law. -/
theorem no_collision_parcellation (s : Entrusting) (h : s.kind = .parcellationPlan) :
    ¬ Collide entrustDirectly chooseByProcurement s := by
  intro ⟨_, ⟨⟨hk, _⟩, _⟩, _⟩
  rw [h] at hk
  exact Bool.noConfusion hk

/-- Control: neither is there one for a spatial or urban plan, which ZDK čl. 45 st. 2 does not list. -/
theorem no_collision_development_plan (s : Entrusting) (h : s.kind.listedInZdk45 = false) :
    ¬ Collide entrustDirectly chooseByProcurement s := by
  intro ⟨⟨⟨hk, _⟩, _⟩, _, _⟩
  rw [h] at hk
  exact Bool.noConfusion hk

end BihLaw.Findings.Bih0725
