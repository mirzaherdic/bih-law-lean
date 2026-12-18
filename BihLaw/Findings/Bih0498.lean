import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0498: a later transfer of an unfinished building: exempt as a supply of real property that is not the first transfer of newly built property (Zakon o PDV čl. 25 tač. 2) vs never exempt (Pravilnik o primjeni Zakona o PDV čl. 33 st. 2 with čl. 8 st. 1 tač. a, since 47/22)

Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25; the
Parliamentary Assembly's unofficial consolidated text of April 2025, corrected in `corpus/` against 46/23, 80/23 and
20/25, none of which touches čl. 4 or 25). The Indirect Taxation Authority Governing Board's Pravilnik o primjeni Zakona
o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05 with thirteen amending rulebooks to 45/26 applied in
`corpus/`), adopted under law čl. 70 st. 2 ('UIO donosi propise za provođenje ovog zakona, uključujući i kriterije u vezi
s oslobađanjima, te način na koji se mogu ostvariti'); law čl. 31: 'UIO propisuje uslove za primjenu oslobađanja
propisanih čl. 24. - 30. ovog zakona.' Formalized in MH-583.

Dates. Rulebook čl. 8 st. 1 and čl. 33 st. 1–2 are the text of the Pravilnik o izmjenama Pravilnika o primjeni Zakona o
porezu na dodanu vrijednost, Službeni glasnik BiH 47/22 (issue of 19.7.2022), čl. 1 and 3, read in MH-583 in the issue's
PDF on sluzbenilist.ba: čl. 10 'Ovaj pravilnik stupa na snagu osmog dana od dana objavljivanja', i.e. 27.7.2022. The
later amendments 87/22, 62/23, 25/25 (which replaces čl. 33 st. 3 only) and 45/26 leave them as they are. Law čl. 25 is
read in the current consolidation. Both govern together from 27.7.2022 to this day.

Law čl. 4 st. 3 tač. 4: a supply of goods is also 'prijenos prava raspolaganja na novosagrađenim građevinskim objektima
ili ekonomski djeljivim cjelinama u okviru tih objekata'. čl. 25: 'Sljedeće se oslobađa od plaćanja PDV-a: … 2. promet
nepokretne imovine, izuzev prvog prijenosa prava svojine ili prava raspolaganja novoizgrađenom nepokretnom imovinom'.
The law does not define 'novoizgrađena'.
Rulebook čl. 8 st. 1: 'Novosagrađenim građevinskim objektom iz člana 4. stav (3) tačka 4. Zakona smatra se: a) nedovršen
građevinski objekat i/ili ekonomski djeljiva cjelina u sklopu objekata u bilo kojoj fazi izgradnje, b) završen
građevinski objekat … koja nije upotrebljavana ili je upotrebljavana kraće od dvije godine …'. čl. 33 st. 1: the
exemption 'odnosi se na svaki promet nepokretne imovine, izuzev prvog prijenosa prava raspolaganja novosagrađenim
građevinskim objektom … u smislu člana 4. stav (3) tačka 4. Zakona i člana 8. stav (1) tačka b) ovog pravilnika.'
St. 2: 'Oslobađanje iz stava (1) ovog člana ne odnosi se na promet objekta i/ili ekonomski djeljive cjeline u sklopu
objekata iz člana 8. stav (1) tačka a) ovog pravilnika, neovisno od eventualne upotrebe.'

Modelling choices.
* Situation: a supply by a VAT taxpayer; whether it is a supply of real property (a building with its land); whether the
  building is unfinished, in any phase of construction (rulebook čl. 8 st. 1 tač. a); whether it is newly built in the
  law's sense; whether it is the first transfer of ownership or of the right of disposal of it. Conduct: whether the
  supplier charges VAT on it.
* Law čl. 25 tač. 2 is read as a permission: an exempt supply may be invoiced without VAT. That is all the claim needs
  (whether the law also forbids charging VAT on it is left open).
* The law's exception is read with the rulebook's čl. 8 st. 1 tač. a: an unfinished building is newly built property, so
  its first transfer is taxable under both texts (that reading widens the law's exception, against the conflict). On the
  reading that an unfinished building is not 'novoizgrađena' at all, the law exempts even its first transfer and the
  collision only grows; the witness collides on both (`collide_either_reading`).
* Rulebook čl. 33 st. 2 is a duty: the exemption does not apply, the supply of goods (law čl. 4 st. 3 tač. 4) is taxable,
  so VAT is charged.
* Neither law čl. 31 (conditions 'za primjenu oslobađanja') nor čl. 70 st. 2 ('kriterije u vezi s oslobađanjima') is read
  as letting the UIO take away an exemption the law grants for a class of supplies; neither is a clause the law's
  exemption yields to, so `yields` stays unset.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0498

open BihLaw

/-- A supply by a VAT taxpayer. -/
structure Supply where
  /-- A supply of real property, a building with its land (law čl. 25 tač. 2; rulebook čl. 33). -/
  realProperty : Bool
  /-- The building is unfinished, in any phase of construction (rulebook čl. 8 st. 1 tač. a). -/
  unfinished : Bool
  /-- The property is newly built in the sense of law čl. 25 tač. 2 (and čl. 4 st. 3 tač. 4). -/
  newlyBuilt : Bool
  /-- The first transfer of ownership or of the right of disposal of the property (law čl. 25 tač. 2). -/
  firstTransfer : Bool
  deriving Repr

/-- What the supplier does. -/
structure Invoice where
  /-- VAT is charged on the supply. -/
  chargesVat : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 25 tač. 2: "Sljedeće se oslobađa od plaćanja PDV-a: … 2. promet nepokretne imovine, izuzev prvog prijenosa
prava svojine ili prava raspolaganja novoizgrađenom nepokretnom imovinom".

Conditions encoded: a supply of real property that is not the first transfer of newly built property. Allowed: no VAT
charged. -/
def exempt : Norm Supply Invoice :=
  { source := lawSrc "čl. 25 tač. 2"
    scope := fun s => s.realProperty = true ∧ ¬ (s.firstTransfer = true ∧ s.newlyBuilt = true)
    deontic := .permission fun _ i => i.chargesVat = false }

/-- Rulebook čl. 33 st. 2: "Oslobađanje iz stava (1) ovog člana ne odnosi se na promet objekta i/ili ekonomski djeljive
cjeline u sklopu objekata iz člana 8. stav (1) tačka a) ovog pravilnika, neovisno od eventualne upotrebe.", with čl. 8
st. 1 tač. a ("nedovršen građevinski objekat … u bilo kojoj fazi izgradnje").

Conditions encoded: a supply of real property that is an unfinished building. Compliant: VAT is charged. -/
def notExempt : Norm Supply Invoice :=
  { source := rulebookSrc "čl. 33 st. 2"
    scope := fun s => s.realProperty = true ∧ s.unfinished = true
    deontic := .duty fun _ i => i.chargesVat = true }

/-- Witness: developer B resells to company C the unfinished shell it bought from developer A. -/
def witness : Supply := { realProperty := true, unfinished := true, newlyBuilt := true, firstTransfer := false }

theorem collide_of (s : Supply) (hr : s.realProperty = true) (hu : s.unfinished = true)
    (hf : s.firstTransfer = false) : Collide notExempt exempt s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hu⟩,
    Norm.applies_of_no_exceptions rfl ⟨hr, fun ⟨h, _⟩ => by rw [hf] at h; exact Bool.noConfusion h⟩,
    ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

theorem collide : Collide notExempt exempt witness := collide_of witness rfl rfl rfl

/-- The witness in words: in 2026 developer A, registered for VAT, sells the unfinished shell of an apartment building
to developer B: the first transfer, taxable under both texts. B does no work on it and resells the still unfinished shell
to company C. Under law čl. 25 tač. 2 that second sale is a supply of real property that is not the first transfer of
newly built property, so it is exempt and B may invoice it without VAT. Under rulebook čl. 33 st. 2 the exemption never
applies to an unfinished building, so B must charge VAT. The rulebook forbids what the law allows. It is a bylaw of the
law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict notExempt exempt :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The collision does not depend on whether an unfinished building is 'novoizgrađena' in the law's sense. -/
theorem collide_either_reading (b : Bool) : Collide notExempt exempt { witness with newlyBuilt := b } :=
  collide_of _ rfl rfl rfl

/-- Control: the first transfer of an unfinished building, read as newly built, is taxable under both texts; nothing
collides. -/
theorem no_collision_first_transfer (s : Supply) (hf : s.firstTransfer = true) (hn : s.newlyBuilt = true) :
    ¬ Collide notExempt exempt s := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  exact h ⟨hf, hn⟩

/-- Control: a finished building is not under rulebook čl. 33 st. 2; nothing collides with it. -/
theorem no_collision_finished (s : Supply) (h : s.unfinished = false) : ¬ Collide notExempt exempt s := by
  intro ⟨⟨⟨_, hu⟩, _⟩, _⟩
  rw [h] at hu
  exact Bool.noConfusion hu

end BihLaw.Findings.Bih0498
