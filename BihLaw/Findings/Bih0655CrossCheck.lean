import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0655, cross-check (MH-1096)

Second formalization, written without reading `BihLaw.Findings.Bih0655` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1096 and the texts in
`corpus/canton-posavski/zakon-o-prostornom-uredjenju-i-gradjenju-zupanije-posavske/` (ZP),
`corpus/fbih/zakon-o-prostornom-planiranju-i-koristenju-zemljista-na-nivou-federacije-bosne-i-hercegovine/` (FBiH) and
`corpus/fbih/uredba-o-jedinstvenoj-metodologiji-za-izradu-planskih-dokumenata/`.

**The texts.**

* ZP čl. 22 st. 2: "Izbor nosioca izrade provedbenog planskog dokumenta financiranog od strane investitora koji želi
  da gradi u granicama obuhvata planirane prostorne cjeline, izvršit će investitor."
* ZP čl. 25 st. 1 (B): the provedbeni planski dokumenti are the zoning plan, the regulacijski plan and the
  urbanistički projekt. čl. 37 st. 2: an investor with a special interest "može svojim sredstvima financirati izradu
  provedbenog planskog dokumenta".
* ZP čl. 41 st. 1: the nositelj pripreme is the Ministry for the Assembly's documents and the city or municipal
  service for the council's. čl. 43 st. 1, 2: the nositelj pripreme entrusts the making to a nositelj izrade, chosen by
  public tender under the procurement law. That is the canton's own general rule; čl. 22 st. 2 is its special rule for
  the investor-financed document.
* FBiH čl. 26 st. 1: "Izrada planskog dokumenta može se povjeriti pravnom licu registriranom za obavljanje tih poslova
  (u daljnjem tekstu: nosilac izrade dokumenta)." st. 2: "Izbor nosioca izrade planskog dokumenta izvršit će nosilac
  pripreme za izradu planskog dokumenta u skladu sa Zakonom o javnim nabavkama Bosne i Hercegovine («Službeni glasnik
  BiH», br. 9/04)."
* FBiH čl. 6 st. 2 tač. 3: the zoning plan, regulacioni planovi and urbanistički projekti are planski dokumenti.
  čl. 22 st. 5: detailed plans are paid from the budgets "i iz drugih izvora", so money from an investor does not take a
  plan out of the law, and čl. 26 has no exception for it.
* Uredba čl. 4: the maker is chosen "u skladu sa odredbama člana 26." of the FBiH law; čl. 62 st. 1 applies čl. 3 to 8
  to the holder and the maker of a regulacioni plan; čl. 1: it governs documents "na svim nivoima".

**Does FBiH čl. 26 reach a canton's or municipality's document?** The act's title and čl. 1 speak of planning "na nivou
Federacije", and čl. 2 st. 2 of documents "iz nadležnosti Federacije". But Part III speaks of any planski dokument: the
decision to prepare it is made by "Parlament, zakonodavno tijelo kantona ili općinsko vijeće" (čl. 23 st. 1), and čl. 24
st. 4 leaves to cantonal law only who the nosilac pripreme of such a document is, not who chooses the maker. Uredba čl. 1
and 4 read čl. 26 so, and čl. 116a obliges the cantonal assemblies to align their laws. So it does. ZP čl. 39 st. 2 itself
refers the preparation procedure to that Uredba.

**Conduct.** Who chooses the maker, and whether under the procurement law. "Izvršit će" in both texts assigns the one
choice to one person.

**The collision.** A company that wants to build finances the regulacijski plan of a municipality. ZP law: the company
chooses the maker. FBiH law: the municipal service, the holder of preparation, chooses it.

**Priority.** Different legal orders, and neither text yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0655CrossCheck

open BihLaw

/-- Who may hold a role in the preparation of the document. -/
inductive Party where
  | ministry
  | municipalService
  | company
  deriving Repr, DecidableEq

/-- The planning documents of ZP čl. 25 st. 1. -/
inductive Document where
  | prostorniPlan
  | urbanistickiPlan
  | zoningPlan
  | regulacijskiPlan
  | urbanistickiProjekt
  | planParcelacije
  deriving Repr, DecidableEq

/-- ZP čl. 25 st. 1 (B): "Provedbeni planski dokumenti". -/
def Document.provedbeni : Document → Prop
  | .zoningPlan | .regulacijskiPlan | .urbanistickiProjekt => True
  | _ => False

/-- FBiH čl. 6 st. 2: the planski dokumenti of the federal law (it has no plan parcelacije). -/
def Document.federalPlanski : Document → Prop
  | .planParcelacije => False
  | _ => True

/-- The choice of the maker of a planning document in the Županija Posavska whose preparation the Assembly or a council
has decided. -/
structure Situation where
  document : Document
  /-- the making is entrusted to a registered legal person, a nosilac izrade (FBiH čl. 26 st. 1; ZP čl. 43 st. 1) -/
  entrusted : Bool
  /-- the investor pays for the document (ZP čl. 22 st. 2, čl. 37 st. 2) -/
  investorFinances : Bool
  /-- the investor wants to build within the area the document covers (ZP čl. 22 st. 2) -/
  wantsToBuildWithin : Bool
  investor : Party
  /-- the nosilac pripreme (ZP čl. 41 st. 1, to which FBiH čl. 24 st. 4 refers) -/
  holder : Party
  deriving Repr, DecidableEq

structure Conduct where
  /-- who chooses the nosilac izrade -/
  chooser : Party
  /-- the choice is made under the Zakon o javnim nabavkama BiH -/
  procurement : Bool
  deriving Repr, DecidableEq

/-- ZP čl. 22 st. 2. Conditions: a "provedbeni planski dokument", "financiran od strane investitora koji želi da gradi u
granicama obuhvata planirane prostorne cjeline", with a "nosilac izrade" to choose. Duty: "Izbor … izvršit će
investitor". -/
def cantonInvestorChooses : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Posavski", rank := .law,
        act := "Zakon o prostornom uređenju i građenju Županije Posavske",
        gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article := "čl. 22 st. 2" }
    enacted := 20160726
    scope := fun s => s.document.provedbeni ∧ s.entrusted = true ∧ s.investorFinances = true ∧
      s.wantsToBuildWithin = true
    deontic := .duty fun s c => c.chooser = s.investor }

/-- FBiH čl. 26 st. 2, with čl. 6 st. 2, čl. 23 st. 1, čl. 24 st. 4 and čl. 26 st. 1. Conditions: a "planski dokument"
whose making is entrusted to a "nosilac izrade", whoever pays for it (čl. 22 st. 5). Duty: "Izbor … izvršit će nosilac
pripreme … u skladu sa Zakonom o javnim nabavkama Bosne i Hercegovine". -/
def fbihHolderChooses : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
        article := "čl. 26 st. 2" }
    scope := fun s => s.document.federalPlanski ∧ s.entrusted = true
    deontic := .duty fun s c => c.chooser = s.holder ∧ c.procurement = true }

/-- The witness: a company that wants to build finances the regulacijski plan of a municipality; the municipal service
is the holder of its preparation, and the making is entrusted to a registered legal person. -/
def witness : Situation :=
  { document := .regulacijskiPlan, entrusted := true, investorFinances := true, wantsToBuildWithin := true,
    investor := .company, holder := .municipalService }

theorem collide : Collide cantonInvestorChooses fbihHolderChooses witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨trivial, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩,
    fun _ ⟨hi, hh, _⟩ => Party.noConfusion (hi.symm.trans hh)⟩

theorem unsettled : ¬ Settled cantonInvestorChooses fbihHolderChooses ∧
    ¬ Settled fbihHolderChooses cantonInvestorChooses :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Control: where the investor is itself the holder of preparation, the two duties can be met together. -/
theorem no_clash_when_investor_is_holder (s : Situation) (h : s.investor = s.holder) :
    ¬ Deontic.Clash cantonInvestorChooses.deontic fbihHolderChooses.deontic s :=
  fun hc => hc ⟨s.holder, true⟩ ⟨h.symm, rfl, rfl⟩

/-- A company finances the regulacijski plan of the area it wants to build in, and the municipal service is the holder
of preparation. The plan is a provedbeni planski dokument financed by an investor (ZP čl. 22 st. 2: the investor chooses
the maker) and a planski dokument of a municipality (FBiH čl. 26 st. 2: the holder of preparation chooses the maker under
the procurement law). No one choice is made by both. Different legal orders; neither yields. -/
theorem conflict : GenuineConflict cantonInvestorChooses fbihHolderChooses :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0655CrossCheck
