import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0817, cross-check (MH-1141)

Second formalization, written without reading `BihLaw.Findings.Bih0817` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-zapadnohercegovacki/zakon-o-prostornom-uredjenju/` (čl. 50 as replaced by 23/25) and
`corpus/canton-zapadnohercegovacki/zakon-o-gradjenju/` (čl. 46; čl. 47 as replaced by 23/25).

**The law.** Zakon o prostornom uređenju, čl. 50:

* st. 1: "Lokacijsku dozvolu izdaje gradska odnosno općinska služba uprave … na čijem se području planira zahvat u
  prostoru …, ako ovim ili posebnim zakonom nije drugačije određeno."
* st. 2: "Lokacijsku dozvolu za zahvate u prostoru koji se planiraju izvesti na području više općina izdaje nadležna
  gradska odnosno općinska služba, kojoj je podnesen zahtjev …, u suglasnosti s nadležnim službama ostalih jedinica
  lokalne samouprave na području kojih se planira zahvat u prostoru."
* st. 3: "Iznimno od stavka (1) ovog članka Ministarstvo, po pribavljenom mišljenju nadležne gradske odnosno općinske
  službe, izdaje lokacijsku dozvolu: a) za objekte za koje građevnu dozvolu izdaje Ministarstvo, …"
* st. 5: "Za pojedinačne zahvate u prostoru iz stavka (3) ovog članka Ministarstvo može prenijeti nadležnost …
  nadležnoj gradskoj odnosno općinskoj službi."

Zakon o građenju, čl. 47 st. 1: "Ministarstvo izdaje građevnu dozvolu za sljedeće građevine a) … 1) regionalnu cestu …
b) … 2) dalekovod od 35 do 220 kV …"; čl. 46 st. 3 gives the Ministry the building permit "za građenje građevina iz
članka 47."; st. 4 lets it transfer single buildings to the municipal service.

**Readings.**

* The proviso 'ako ovim ili posebnim zakonom nije drugačije određeno' stands in st. 1 only, and st. 3 is an exception
  'od stavka (1)' only. No words order st. 2 and st. 3.
* The two scopes cross: a house on the border of two municipalities is under st. 2 only, a regional road inside one
  municipality under st. 3 only. So neither is *lex specialis* to the other.
* 'Objekti za koje građevnu dozvolu izdaje Ministarstvo' are the buildings of čl. 47 of the Zakon o građenju, unless the
  Ministry transferred the building permit (čl. 46 st. 4). One could say that čl. 46 st. 2 of that law gives the
  building permit too to the municipal service when the building lies in several units, so that st. 3 tač. a is not met
  there. On that reading the norms never meet (`no_overlap_if_46_2_prevails`). It is not taken: čl. 47 st. 1 names the
  buildings without that reservation; čl. 46 st. 3 is again an exception 'od stavka (1)' only; and čl. 46 st. 2 gives the
  permit to the service 'koja je izdala lokacijsku dozvolu', so it presupposes that a service, not the Ministry, was
  competent for the location permit, which is the question here.
* `enacted` is the entry into force of 23/25, which wrote čl. 50; it was corrected after the comparison with the first
  module (this session had the date of 7/24) and changes nothing, since one act is never ordered by *posterior*.
* The opinion of st. 3 does not replace the agreement of st. 2, and the issuing body alone already differs.
-/

namespace BihLaw.Findings.Bih0817CrossCheck

open BihLaw

/-- The building the location permit is asked for, by the lists of čl. 47 of the Zakon o građenju. -/
inductive Objekt where
  /-- čl. 47 st. 1 tač. a podtač. 1: "regionalnu cestu (gornji i donji stroj) s pripadajućim objektima" -/
  | regionalnaCesta
  /-- a power line of the given voltage; čl. 47 st. 1 tač. b podtač. 2: "dalekovod od 35 do 220 kV" -/
  | dalekovod (kV : Nat)
  /-- any other building listed in čl. 47 st. 1 or 2 -/
  | drugiIzClana47
  /-- a building čl. 47 does not list -/
  | ostalo
  deriving Repr, DecidableEq

/-- The building is one of those in čl. 47 st. 1–2. -/
def Objekt.IzClana47 : Objekt → Prop
  | .regionalnaCesta => True
  | .dalekovod kV => 35 ≤ kV ∧ kV ≤ 220
  | .drugiIzClana47 => True
  | .ostalo => False

/-- A request for a location permit for a building in the canton. -/
structure Situation where
  objekt : Objekt
  /-- in how many municipalities the works are planned ('na području više općina': more than one) -/
  brojOpcina : Nat
  /-- the Ministry transferred the building permit for this building (Zakon o građenju čl. 46 st. 4) -/
  gradjevnaPrenesena : Bool
  /-- the Ministry transferred the location permit for these works (čl. 50 st. 5) -/
  lokacijskaPrenesena : Bool
  deriving Repr, DecidableEq

/-- Who issues the location permit. -/
inductive Tijelo where
  /-- the city or municipal service to which the request was submitted -/
  | sluzbaKojojJePodnesenZahtjev
  | drugaSluzba
  | ministarstvo
  deriving Repr, DecidableEq

/-- How the permit is issued. -/
structure Izdavanje where
  izdaje : Tijelo
  /-- with the agreement of the services of the other units (st. 2) -/
  suglasnostOstalih : Bool
  /-- after obtaining the opinion of the competent city or municipal service (st. 3) -/
  misljenjeSluzbe : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/24, 23/25", article }

/-- Čl. 50 st. 2: works planned 'na području više općina': the service to which the request was submitted issues the
permit, 'u suglasnosti s nadležnim službama ostalih jedinica lokalne samouprave'. -/
def stav2 : Norm Situation Izdavanje :=
  { source := src "čl. 50 st. 2", enacted := 20251029,
    scope := fun s => 1 < s.brojOpcina,
    deontic := .duty fun _ c => c.izdaje = .sluzbaKojojJePodnesenZahtjev ∧ c.suglasnostOstalih = true }

/-- Čl. 50 st. 3 tač. a: 'objekti za koje građevnu dozvolu izdaje Ministarstvo' (Zakon o građenju čl. 46 st. 3 and
čl. 47, without a transfer under čl. 46 st. 4): the Ministry issues the permit 'po pribavljenom mišljenju nadležne
gradske odnosno općinske službe'. Exception: a transfer of the single works to the service (st. 5). -/
def stav3a : Norm Situation Izdavanje :=
  { source := src "čl. 50 st. 3 tač. a", enacted := 20251029,
    scope := fun s => s.objekt.IzClana47 ∧ s.gradjevnaPrenesena = false,
    exceptions := [{ source := src "čl. 50 st. 5", holds := fun s => s.lokacijskaPrenesena = true }],
    deontic := .duty fun _ c => c.izdaje = .ministarstvo ∧ c.misljenjeSluzbe = true }

/-- In every situation both paragraphs govern, no way of issuing the permit honours both. -/
theorem collide_whenever_both {s : Situation} (h₂ : stav2.applies s) (h₃ : stav3a.applies s) :
    Collide stav2 stav3a s := by
  refine ⟨h₂, h₃, ?_⟩
  intro c h
  have e₁ : c.izdaje = .sluzbaKojojJePodnesenZahtjev := h.1.1
  have e₂ : c.izdaje = .ministarstvo := h.2.1
  rw [e₁] at e₂
  cases e₂

/-- The conditions cross and no clause orders the two paragraphs of one article. -/
theorem unsettled : ¬ Settled stav2 stav3a ∧ ¬ Settled stav3a stav2 :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.ostalo, 2, false, false⟩) (show 1 < 2 by decide) (fun h => h.1))
    (not_moreSpecific_of (t := ⟨.regionalnaCesta, 1, false, false⟩) ⟨trivial, rfl⟩
      (show ¬ 1 < 1 by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem conflict_of {o : Objekt} (ho : o.IzClana47) : GenuineConflict stav2 stav3a := by
  refine ⟨⟨o, 2, false, false⟩, collide_whenever_both ?_ ?_, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl (show 1 < 2 by decide)
  · refine ⟨⟨ho, rfl⟩, ?_⟩
    intro e he
    rw [List.mem_singleton.mp he]
    exact Bool.false_ne_true

/-- A regional road planned through two municipalities, nothing transferred. It is planned 'na području više općina', so
the service that received the request issues the location permit (st. 2); the Ministry issues its building permit, so the
Ministry issues the location permit (st. 3 tač. a). -/
theorem conflict : GenuineConflict stav2 stav3a := conflict_of (o := .regionalnaCesta) trivial

/-- The same for a 110 kV power line. -/
theorem conflict_dalekovod : GenuineConflict stav2 stav3a :=
  conflict_of (o := .dalekovod 110) ⟨by decide, by decide⟩

/-! ## Controls -/

/-- Where the Ministry transferred the location permit (st. 5), st. 3 no longer governs and nothing collides. -/
theorem no_collision_if_transferred {s : Situation} (h : s.lokacijskaPrenesena = true) :
    ¬ Collide stav2 stav3a s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

/-- The reading not taken: if čl. 46 st. 2 of the Zakon o građenju removed the Ministry's competence for the building
permit in several units, 'objekti za koje građevnu dozvolu izdaje Ministarstvo' would lie in one unit only, and no works
would fall under both paragraphs. -/
theorem no_overlap_if_46_2_prevails (s : Situation) :
    ¬ (stav2.scope s ∧ (stav3a.scope s ∧ ¬ 1 < s.brojOpcina)) :=
  fun h => h.2.2 h.1

end BihLaw.Findings.Bih0817CrossCheck
