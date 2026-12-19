import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0547, cross-check (MH-626)

Second formalization, written without reading `BihLaw.Findings.Bih0547` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-626 and the text in
`corpus/canton-unsko-sanski/zakon-o-prostornom-uredjenju-i-gradjenju/` (the official consolidated text 8/25
with the amending law 8/26 applied by the project; 8/26 does not touch čl. 64; see its `meta.json`).

**The texts** (Zakon o prostornom uređenju i građenju, Službeni glasnik Unsko-sanskog kantona 8/25 –
prečišćeni tekst, 8/26), čl. 64 "Izdavanje lokacijske informacije":

* st. 1: "Zahtjev za izdavanje lokacijske informacije podnosi se općinskom organu uprave nadležnom za
  poslove prostornog uređenja, odnosno Ministarstvu, zavisno od nivoa nadležnosti."
* st. 3: "Zahtjev za izdavanje lokacijske informacije podnosi se Ministarstvu za: a) izgradnju građevina i
  vršenje drugih zahvata od značaja za Kanton, b) izgradnju građevina i vršenje drugih zahvata koji će se
  vršiti na područjima dvije ili više općina, c) izgradnju građevina i vršenje drugih zahvata koji mogu u
  znatnoj mjeri uticati na okoliš Kantona, a koji nisu obuhvaćeni Uredbom o građevinama i zahvatima od
  značaja za Federaciju BiH … za koju lokacijsku informaciju izdaje Federalno Ministarstvo prostornog
  uređenja …"
* st. 4: "Iznimno, od odredbi stava (3) tačka b) ovoga člana za građevine saobraćajne, komunalne i
  energetske infrastrukture zahtjev za izdavanje lokacijske informacije se podnosi općinskom organu uprave
  nadležnom za poslove prostornog uređenja za dio infrastrukture koji se odnosi na područje te općine."
* st. 5: "Za objekte iz stava (3) ovog člana Ministarstvo će izdati lokacijsku informaciju na osnovu
  pribavljenog mišljenja općinskog organa uprave …"
* st. 6: "Građevine i zahvate iz stava (3) tačke a) i c) ovog člana, utvrdit će Vlada Kantona posebnim
  propisom …"
* st. 7: "Ministarstvo, odnosno općinski organ uprave nadležan za poslove prostornog uređenja dužni su
  zahtjev za izdavanje lokacijske informacije riješiti u roku od 8 dana …"
* čl. 71 st. 4 (the parallel rule for the urban planning consent, 8/26): "Iznimno, od odredbe člana 64.
  stav (3) tačka b), za građevine saobraćajne, komunalne i energetske infrastrukture zahtjev za izdavanje
  urbanističke saglasnosti se podnosi općinskom / gradskom organu uprave … za dio infrastrukture koji se
  odnosi na područje te općine, ako ista čini zasebnu funkcionalnu cjelinu." It is not one of the two norms;
  it shows the legislator again limiting the exception to tač. b.

**The norms.** The conduct is the body the request is filed with (one of the two bodies st. 1 and st. 7
name; st. 7 has the body that receives the request decide it, so a request has one addressee).

* `st3a`: tač. a, works "od značaja za Kanton" (listed by the Government's regulation of st. 6): file with
  the Ministry.
* `st3c`: tač. c, works that may considerably affect the Canton's environment and are not covered by the
  federal Uredba: file with the Ministry.
* `st3b`: tač. b, works on the areas of two or more municipalities: file with the Ministry, **except** (st. 4,
  an `Exception`) a request for the part, in one municipality, of transport, communal or energy
  infrastructure.
* `st4`: st. 4 as a rule of its own: for transport, communal or energy infrastructure on the areas of two or
  more municipalities (its cases are those of tač. b, "Iznimno, od odredbi stava (3) tačka b)"), the request
  for the part relating to one municipality's area: file with that municipality's authority.

**The witness** (`witness`): a regional road (transport infrastructure) listed by the Government as of
significance for the Canton, running through two municipalities; the request is for location information
for the part in one of them. tač. a sends the request to the Ministry; st. 4 sends it to the municipal
authority; no filing is with both. st. 4 is an exception from tač. b only and says nothing of tač. a or c.
The two norms are of one act; their conditions cross (a cantonal building inside one municipality falls
under tač. a only, infrastructure not of cantonal significance crossing two municipalities under st. 4
only), so *lex specialis* does not order them, *posterior* never orders one act's provisions, and neither
text has a priority clause: genuine (`conflict`). tač. c gives the same against st. 4 (`conflict_c`).

**Readings.**

* *'od značaja za Kanton'* is a listing by a general act of the Government (st. 6), so it is a fact about
  the building (`cantonal`), not a case-by-case judgment, and is not modelled as an `OpenTerm`. The
  regulation is not in the corpus: whether it lists such infrastructure today was not checked. The law
  itself puts no limit on what the Government may list, and regional roads, water-supply and energy lines
  crossing municipal borders are the typical works of cantonal significance.
* *A request for a part of such works* is still a request "za izgradnju građevina … od značaja za Kanton":
  tač. a looks at the works, and st. 4 does not make the part a work of its own.
* *The reconciling reading* (`apart_on_exception_only_reading`): st. 4, being an exception from tač. b only,
  could be read as reaching only works that tač. b alone sends to the Ministry, leaving tač. a and c (and
  st. 1, "zavisno od nivoa nadležnosti") untouched. On that reading st. 4 collides with neither. The words of
  st. 4 do not state that restriction: they give the municipal authority every request for the part of such
  infrastructure. The conflict is proved on the words; the restriction is the most likely way a body would
  resolve it, and that it is needed is the defect.
-/

namespace BihLaw.Findings.Bih0547CrossCheck

open BihLaw

/-- A request for location information. -/
structure Request where
  /-- the works are "građevine saobraćajne, komunalne i energetske infrastrukture" (st. 4) -/
  infrastructure : Bool
  /-- the works are "od značaja za Kanton" (st. 3 tač. a), as the Government's regulation (st. 6) lists them -/
  cantonal : Bool
  /-- the works "mogu u znatnoj mjeri uticati na okoliš Kantona" (st. 3 tač. c) -/
  envCanton : Bool
  /-- the works are covered by the federal Uredba (then the Federal Ministry issues it, st. 3 tač. c) -/
  federalDecree : Bool
  /-- the number of municipalities on whose areas the works will be done (st. 3 tač. b) -/
  municipalities : Nat
  /-- the request is for "dio infrastrukture koji se odnosi na područje te općine" (st. 4) -/
  partInOneMunicipality : Bool
  deriving DecidableEq, Repr

/-- The bodies st. 1 and st. 7 name. -/
inductive Body where
  /-- "Ministarstvo" (the cantonal ministry for spatial planning) -/
  | ministry
  /-- "općinski organ uprave nadležan za poslove prostornog uređenja" -/
  | municipal
  deriving DecidableEq, Repr

/-- The body the request is filed with. -/
structure Filing where
  filedWith : Body
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- čl. 64 st. 3 tač. a: "Zahtjev … podnosi se Ministarstvu za: a) izgradnju građevina i vršenje drugih
zahvata od značaja za Kanton". Condition: the works are of significance for the Canton. -/
def st3a : Norm Request Filing :=
  { source := src "čl. 64 st. 3 tač. a"
    scope := fun r => r.cantonal = true
    deontic := .duty fun _ f => f.filedWith = .ministry }

/-- čl. 64 st. 3 tač. c: "… c) izgradnju građevina i vršenje drugih zahvata koji mogu u znatnoj mjeri
uticati na okoliš Kantona, a koji nisu obuhvaćeni Uredbom …". Conditions: the effect on the Canton's
environment, and not covered by the federal Uredba. -/
def st3c : Norm Request Filing :=
  { source := src "čl. 64 st. 3 tač. c"
    scope := fun r => r.envCanton = true ∧ r.federalDecree = false
    deontic := .duty fun _ f => f.filedWith = .ministry }

/-- čl. 64 st. 4 as the exception it is to tač. b: "Iznimno, od odredbi stava (3) tačka b) ovoga člana za
građevine saobraćajne, komunalne i energetske infrastrukture … za dio infrastrukture koji se odnosi na
područje te općine." -/
def st4Exception : Exception Request :=
  { source := src "čl. 64 st. 4"
    holds := fun r => r.infrastructure = true ∧ r.partInOneMunicipality = true }

/-- čl. 64 st. 3 tač. b: "… b) izgradnju građevina i vršenje drugih zahvata koji će se vršiti na područjima
dvije ili više općina", with the exception of st. 4. -/
def st3b : Norm Request Filing :=
  { source := src "čl. 64 st. 3 tač. b"
    scope := fun r => r.municipalities ≥ 2
    exceptions := [st4Exception]
    deontic := .duty fun _ f => f.filedWith = .ministry }

/-- čl. 64 st. 4 as a rule: "Iznimno, od odredbi stava (3) tačka b) ovoga člana za građevine saobraćajne,
komunalne i energetske infrastrukture zahtjev za izdavanje lokacijske informacije se podnosi općinskom
organu uprave nadležnom za poslove prostornog uređenja za dio infrastrukture koji se odnosi na područje te
općine." Conditions: transport, communal or energy infrastructure; works on the areas of two or more
municipalities (the cases of tač. b it is an exception from); the request is for the part in one
municipality. -/
def st4 : Norm Request Filing :=
  { source := src "čl. 64 st. 4"
    scope := fun r => r.infrastructure = true ∧ r.municipalities ≥ 2 ∧ r.partInOneMunicipality = true
    deontic := .duty fun _ f => f.filedWith = .municipal }

/-- A regional road of significance for the Canton through two municipalities; the request is for the part
in one of them. -/
def witness : Request :=
  { infrastructure := true, cantonal := true, envCanton := false, federalDecree := false,
    municipalities := 2, partInOneMunicipality := true }

theorem collide : Collide st3a st4 witness :=
  ⟨⟨rfl, fun e he => by cases he⟩, ⟨⟨rfl, by decide, rfl⟩, fun e he => by cases he⟩,
    fun f ⟨h1, h2⟩ => by simp only at h1 h2; rw [h1] at h2; cases h2⟩

/-- A cantonal building inside one municipality: tač. a, not st. 4. -/
def cantonalBuilding : Request :=
  { infrastructure := false, cantonal := true, envCanton := false, federalDecree := false,
    municipalities := 1, partInOneMunicipality := false }

/-- Municipal infrastructure through two municipalities, not of cantonal significance: st. 4, not tač. a. -/
def localPipeline : Request :=
  { infrastructure := true, cantonal := false, envCanton := false, federalDecree := false,
    municipalities := 2, partInOneMunicipality := true }

theorem unsettled : ¬ Settled st3a st4 ∧ ¬ Settled st4 st3a :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := cantonalBuilding) rfl (fun h => by cases h.1))
    (not_moreSpecific_of (t := localPipeline) ⟨rfl, by decide, rfl⟩ (fun h => by cases h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The part, in one municipality, of a transport infrastructure of significance for the Canton that runs
through two municipalities: čl. 64 st. 3 tač. a has the request filed with the Ministry, st. 4 with the
municipal authority; no filing is with both, and no priority rule orders the two provisions of one act whose
conditions cross: a genuine conflict. -/
theorem conflict : GenuineConflict st3a st4 :=
  ⟨witness, collide, unsettled⟩

/-- Infrastructure with a considerable effect on the Canton's environment, not under the federal Uredba,
through two municipalities; the request for the part in one of them. -/
def witnessC : Request :=
  { infrastructure := true, cantonal := false, envCanton := true, federalDecree := false,
    municipalities := 2, partInOneMunicipality := true }

/-- tač. c against st. 4, the same way. -/
theorem conflict_c : GenuineConflict st3c st4 :=
  ⟨witnessC,
    ⟨⟨⟨rfl, rfl⟩, fun e he => by cases he⟩, ⟨⟨rfl, by decide, rfl⟩, fun e he => by cases he⟩,
      fun f ⟨h1, h2⟩ => by simp only at h1 h2; rw [h1] at h2; cases h2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { cantonalBuilding with cantonal := false, envCanton := true })
        ⟨rfl, rfl⟩ (fun h => by cases h.1))
      (not_moreSpecific_of (t := localPipeline) ⟨rfl, by decide, rfl⟩ (fun h => by cases h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: tač. b and st. 4 never collide, because st. 4 is tač. b's exception. -/
theorem st3b_st4_apart (r : Request) : ¬ Collide st3b st4 r := by
  intro ⟨⟨_, hex⟩, ⟨⟨hi, _, hp⟩, _⟩, _⟩
  exact hex st4Exception (List.mem_singleton.mpr rfl) ⟨hi, hp⟩

/-- st. 4 on the reconciling reading: it reaches only works that tač. b alone sends to the Ministry (not
under tač. a or c). -/
def st4ExceptionOnly : Norm Request Filing :=
  { st4 with
    scope := fun r => st4.scope r ∧ r.cantonal = false ∧ ¬ (r.envCanton = true ∧ r.federalDecree = false) }

/-- On that reading st. 4 collides with neither tač. a nor tač. c. -/
theorem apart_on_exception_only_reading (r : Request) :
    ¬ Collide st3a st4ExceptionOnly r ∧ ¬ Collide st3c st4ExceptionOnly r := by
  constructor
  · intro ⟨⟨ha, _⟩, ⟨⟨_, hc, _⟩, _⟩, _⟩
    simp only [st3a] at ha
    rw [ha] at hc; cases hc
  · intro ⟨⟨hc, _⟩, ⟨⟨_, _, hn⟩, _⟩, _⟩
    exact hn hc

end BihLaw.Findings.Bih0547CrossCheck
