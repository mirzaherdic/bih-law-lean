import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0060, cross-check (MH-284)

Second formalization, written without reading `BihLaw.Findings.Bih0060` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-radu/`.

**The law.** Zakon o radu of Republika Srpska (Službeni glasnik Republike Srpske 1/16, 66/18, 91/21
(odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26):

* čl. 264 st. 1 tač. 3: "Novačnom kaznom u iznosu od 2.000 KM do 12.000 KM kazniće se za prekršaj
  poslodavac: … 3) ako ne donese i ne objavi pravilnik o radu u smislu člana 3. stav 4. ovog zakona,"
* čl. 3 st. 4: "Poslodavac koji ne prihvati inicijativu reprezentativnog sindikata za pristupanje
  pregovorima za zaključenje kolektivnog ugovora, ne može Pravilnikom o radu da uredi prava i obaveze
  iz radnog odnosa."
* čl. 3 st. 2: rights and duties are regulated by a pravilnik o radu only if (1) there is no
  representative union, (2) no party starts negotiations, (3) the parties do not agree within 60 days,
  or (4) the union does not accept the employer's initiative within 15 days.
* čl. 3 st. 6: "Pravilnik o radu donosi nadležni organ poslodavca određen statutom, odnosno drugim
  internim aktom i lice koje samostalno obavlja preduzetničku djelatnost, ako zapošljava više od 15
  radnika."
* čl. 1 st. 4: rights are regulated "pravilnikom o radu i ugovorom o radu, samo kada je to ovim
  zakonom određeno"; čl. 7 st. 3: a pravilnik o radu is one the employer adopted "u skladu sa
  članom 3."; čl. 1 st. 1: "ako posebnim zakonima nije drugačije određeno".

**The collision.** A company in Republika Srpska receives from the representative union at the
employer an initiative to negotiate a collective agreement and does not accept it. Čl. 3 st. 4
applies: it may not regulate rights and obligations by a pravilnik o radu. The penal provision
čl. 264 st. 1 tač. 3 fines an employer that does not adopt and publish "pravilnik o radu u smislu
člana 3. stav 4.", the pravilnik of exactly that employer. A misdemeanour provision presupposes a
duty: adopt and publish the pravilnik. No conduct does both (`conflict`). Two provisions of one act,
same conditions, no priority clause: no rule settles it.

**Readings.**

* The duty behind čl. 264 st. 1 tač. 3 is read with the conditions of the article it cites: the
  employer of čl. 3 st. 4 (one that did not accept the representative union's initiative). Read more
  broadly ("u smislu" as naming the pravilnik o radu generally), its scope would contain this one and
  the collision would remain; the narrow reading keeps the two scopes equal.
* Most likely the reference meant čl. 3 st. 2 or st. 6 (a drafting slip); as printed, the only
  employer the reference picks out is the one forbidden to adopt the act.
* A pravilnik o radu is by definition an act regulating rights and obligations from employment (čl. 3
  st. 2, čl. 7 st. 3), so adopting one is regulating them by it.
* Čl. 3 st. 6 limits who adopts a pravilnik (an employer's competent organ; an entrepreneur only with
  more than 15 workers). It is put into **both** norms' conditions: an entrepreneur with 15 workers
  or fewer adopts no pravilnik, so neither the fine nor the prohibition has anything to bite on, and
  leaving it in one norm only would make that norm look more special (docs/method.md).
* Čl. 1 st. 1 ("ako posebnim zakonima nije drugačije određeno") is an exception to both alike.
-/

namespace BihLaw.Findings.Bih0060CrossCheck

open BihLaw

/-- An employer in Republika Srpska and its dealings with the unions. -/
structure Employer where
  /-- a legal person or other employer acting through a competent organ (čl. 3 st. 6) -/
  hasCompetentOrgan : Bool
  /-- an entrepreneur ("lice koje samostalno obavlja preduzetničku djelatnost") -/
  entrepreneur : Bool
  workers : Nat
  /-- the representative union took the initiative to negotiate a collective agreement -/
  unionInitiative : Bool
  /-- the employer did not accept it ("ne prihvati inicijativu") -/
  initiativeRefused : Bool
  /-- a special law provides otherwise (čl. 1 st. 1) -/
  specialLawOtherwise : Bool
  deriving Repr, DecidableEq

/-- What the employer does about a pravilnik o radu. -/
structure Conduct where
  adopts : Bool
  publishes : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26",
    article }

/-- čl. 3 st. 6: who adopts a pravilnik o radu. -/
def adopter (e : Employer) : Prop :=
  (e.entrepreneur = false ∧ e.hasCompetentOrgan = true) ∨ (e.entrepreneur = true ∧ 15 < e.workers)

/-- čl. 3 st. 4: the employer did not accept the representative union's initiative. -/
def refusedUnion (e : Employer) : Prop :=
  e.unionInitiative = true ∧ e.initiativeRefused = true

/-- čl. 1 st. 1. -/
def specialLaw : Exception Employer :=
  { source := src "čl. 1 st. 1", holds := fun e => e.specialLawOtherwise = true }

/-- čl. 3 st. 4 (with st. 6). Conditions: an employer who adopts pravilnici (st. 6) and "ne prihvati
inicijativu reprezentativnog sindikata". Duty: it "ne može Pravilnikom o radu da uredi prava i
obaveze iz radnog odnosa": it does not adopt one. -/
def mayNotAdopt : Norm Employer Conduct :=
  { source := src "čl. 3 st. 4",
    scope := fun e => adopter e ∧ refusedUnion e,
    exceptions := [specialLaw],
    deontic := .duty fun _ c => c.adopts = false }

/-- čl. 264 st. 1 tač. 3 (with čl. 3 st. 4 and st. 6). Conditions: the employer of čl. 3 st. 4, as
the reference "u smislu člana 3. stav 4." picks out. Duty implied by the fine for one who "ne donese
i ne objavi pravilnik o radu": adopt and publish it. -/
def mustAdopt : Norm Employer Conduct :=
  { source := src "čl. 264 st. 1 tač. 3",
    scope := fun e => adopter e ∧ refusedUnion e,
    exceptions := [specialLaw],
    deontic := .duty fun _ c => c.adopts = true ∧ c.publishes = true }

/-- The witness: a company (acting through its competent organ) with 40 workers that refused the
representative union's initiative; no special law provides otherwise. -/
def witness : Employer :=
  { hasCompetentOrgan := true, entrepreneur := false, workers := 40, unionInitiative := true,
    initiativeRefused := true, specialLawOtherwise := false }

theorem collide : Collide mustAdopt mayNotAdopt witness := by
  refine ⟨⟨⟨Or.inl ⟨rfl, rfl⟩, rfl, rfl⟩, ?_⟩, ⟨⟨Or.inl ⟨rfl, rfl⟩, rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he
    simp [mustAdopt] at he
    subst he
    simp [specialLaw, witness]
  · intro e he
    simp [mayNotAdopt] at he
    subst he
    simp [specialLaw, witness]
  · intro c ⟨⟨h1, _⟩, h2⟩
    have h2' : c.adopts = false := h2
    rw [h1] at h2'
    cases h2'

/-- Two provisions of one act with the same conditions and no clause on priority. -/
theorem unsettled : ¬ Settled mustAdopt mayNotAdopt ∧ ¬ Settled mayNotAdopt mustAdopt :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A company that refused the representative union's initiative to negotiate: čl. 3 st. 4 forbids
it to regulate rights by a pravilnik o radu, while čl. 264 st. 1 tač. 3 fines it for not adopting
and publishing the pravilnik "u smislu člana 3. stav 4.". Whatever it does, it breaks one. -/
theorem conflict : GenuineConflict mustAdopt mayNotAdopt :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0060CrossCheck
