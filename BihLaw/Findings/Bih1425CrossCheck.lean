import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1425, cross-check (MH-1347)

Second formalization, written without reading `BihLaw.Findings.Bih1425` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1347 and the texts in `corpus/`.

**The texts.**

* USK Zakon o državnoj službi čl. 52: "Državnom službeniku prestaje radni odnos u organu državne službe u sljedećim
  slučajevima: … f) prekobrojnošću, … n) kada u skladu sa propisima o zaštiti tajnih podataka, nakon izvršenih sigurnosnih
  provjera, nadležni organ utvrdi da državni službenik ne ispunjava uvjete u pogledu rukovanja podacima određenog stepena
  tajnosti". Čl. 54: no severance pay "osim u slučajevima iz člana 52. tačka b), f) i m)". Čl. 1, 10 and 93: the bodies and
  the persons covered.
* USK čl. 46 st. 1: "Prekobrojnost nastaje isključivo kao posljedica reorganizacije, smanjenja obima poslova … ili njegovog
  ukidanja"; st. 3 tač. a: a surplus official is moved to a similar vacant post; st. 4: one who refuses it is dismissed.
* State Zakon o zaštiti tajnih podataka čl. 61 st. 1: "Kada osobi koja ima pravo pristupa tajnim podacima bude oduzeta
  dozvola od strane osoba nadležnih za izdavanje dozvole, ona se proglašava prekobrojnom, odnosno stavlja na raspolaganje s
  danom kada odluka … postane konačna. Prekobrojna osoba raspoređuje se isključivo na upražnjena radna mjesta u istoj ili
  drugoj instituciji, u skladu sa Zakonom. U slučaju nemogućnosti raspoređivanja, zbog nepostojanja sličnih radnih mjesta,
  toj osobi prestaje radni odnos uz otpremninu utvrđenu Zakonom." St. 2: surplus arises here "Izuzetno od odredbi tih
  posebnih zakona".
* Čl. 32 st. 2 to 4: the same for persons of the bodies of čl. 30 st. 1 with a security obstacle found by a final decision
  (or who had the check stopped).
* Čl. 58 st. 3: where a new check finds obstacles, the licence is withdrawn. Čl. 2: the law binds "organi uprave na svim
  drugim nivoima vlasti … koje u provođenju svojih zakonskih ovlaštenja proizvode, imaju pristup i koriste te podatke, kao i
  zaposlenici u tim organima".

**Readings.**

* "u skladu sa propisima o zaštiti tajnih podataka" in tač. n belongs to the finding ('nadležni organ utvrdi'), not to what
  follows from it: čl. 52 lists the cases in which the employment ends, tač. n apart from tač. f (surplus), and čl. 54
  treats the two differently. So it is no clause that yields to the state law's consequence.
* A withdrawn licence after a new check is a finding that the official does not meet the conditions for data of that degree.
* Čl. 87 st. 2 of the state law ('trenutno važeći propisi … u slučaju različitih rješenja, primjenjivat će se odredbe ovoga
  zakona') speaks of the laws in force in 2005; the cantonal law is of 2017. It is not encoded as a priority clause; between
  legal orders it would name the norm to apply and not remove the collision.
* What happens to an official who refuses the post offered the state law does not say: the model asks nothing there.

**After the comparison** (MH-1347; only this note was added): `slicnoUpraznjenoMjesto` does not say where the post is. The
first module keeps a post in the same body apart from one elsewhere, since čl. 52 ends the employment 'u organu državne
službe' and a move to another institution may meet it. That milder reading is the right one to rest on, so the witness of
`conflict` is to be read with a post in the same body and none elsewhere.
-/

namespace BihLaw.Findings.Bih1425CrossCheck

open BihLaw

inductive Organ where
  /-- an administration or administrative organization of the canton (čl. 1) -/
  | kantonalnaUprava
  /-- a city or municipal body or another body of čl. 93 -/
  | organIzClana93
  deriving Repr, DecidableEq

structure Situation where
  organ : Organ
  /-- for the bodies of čl. 93: a special law provides otherwise -/
  posebanZakonDrugacije : Bool
  /-- appointed by decision to a civil servant's post (čl. 2 st. 1) and none of the persons of čl. 10 -/
  drzavniSluzbenik : Bool
  /-- the body produces, has access to and uses classified data in its statutory work (state law čl. 2) -/
  organKoristiTajnePodatke : Bool
  /-- the body is one of čl. 30 st. 1 (intelligence, defence, security), the post one where such data are produced -/
  organIzClana30 : Bool
  /-- the security check was carried out -/
  provjeraIzvrsena : Bool
  /-- the competent body found that the conditions for handling data of the degree are not met (a security obstacle) -/
  utvrdjenoDaNeIspunjava : Bool
  /-- the person had the right of access, and those competent to issue the licence withdrew it -/
  dozvolaOduzeta : Bool
  /-- the decision is final -/
  odlukaKonacna : Bool
  /-- a similar vacant post exists in the same or another institution -/
  slicnoUpraznjenoMjesto : Bool
  /-- the official accepts the post offered -/
  prihvataRaspored : Bool
  deriving Repr, DecidableEq

/-- What is done with the official. -/
structure Postupanje where
  proglasenPrekobrojnim : Bool
  rasporedjen : Bool
  prestaoRadniOdnos : Bool
  otpremnina : Bool
  deriving Repr, DecidableEq

/-- Čl. 52 tač. n with čl. 1, 2, 10 and 93; consequence with čl. 54: the employment ends, without severance pay. -/
def kantonalni : Norm Situation Postupanje where
  source :=
    { jurisdiction := .canton "Unsko-sanski", rank := .law
      act := "Zakon o državnoj službi u Unsko-sanskom kantonu"
      gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article := "čl. 52 tač. n" }
  enacted := 20170816
  scope s := s.drzavniSluzbenik = true ∧ (s.organ = .kantonalnaUprava ∨ s.posebanZakonDrugacije = false) ∧
    s.provjeraIzvrsena = true ∧ s.utvrdjenoDaNeIspunjava = true
  deontic := .duty fun _ c => c.prestaoRadniOdnos = true ∧ c.otpremnina = false

/-- The consequence čl. 32 st. 4 and čl. 61 st. 1 share: declared surplus; moved to a similar vacant post where there is one
(and the person accepts it), the employment going on; otherwise the employment ends with severance pay. -/
def prekobrojnost (s : Situation) (c : Postupanje) : Prop :=
  c.proglasenPrekobrojnim = true ∧
    (s.slicnoUpraznjenoMjesto = true → s.prihvataRaspored = true → c.rasporedjen = true ∧ c.prestaoRadniOdnos = false) ∧
    (s.slicnoUpraznjenoMjesto = false → c.prestaoRadniOdnos = true ∧ c.otpremnina = true)

def drzavniIzvor (clan : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti tajnih podataka"
    gazette := "Službeni glasnik BiH 54/05, 12/09", article := clan }

/-- Čl. 61 st. 1 with čl. 2: the licence is withdrawn and the decision final. -/
def cl61 : Norm Situation Postupanje where
  source := drzavniIzvor "čl. 61 st. 1"
  enacted := 20050817
  scope s := s.organKoristiTajnePodatke = true ∧ s.dozvolaOduzeta = true ∧ s.odlukaKonacna = true
  deontic := .duty prekobrojnost

/-- Čl. 32 st. 2 to 4 with čl. 30 st. 1: a security obstacle found by a final decision in a body of čl. 30. -/
def cl32 : Norm Situation Postupanje where
  source := drzavniIzvor "čl. 32 st. 4"
  enacted := 20050817
  scope s := s.organIzClana30 = true ∧ s.utvrdjenoDaNeIspunjava = true ∧ s.odlukaKonacna = true
  deontic := .duty prekobrojnost

/-- An official of the cantonal administration whose licence is withdrawn by a final decision after a new check, with or
without a similar vacant post (`m`); he or she would accept it. `o`: the body is one of čl. 30. -/
def witness (o m : Bool) : Situation :=
  { organ := .kantonalnaUprava, posebanZakonDrugacije := false, drzavniSluzbenik := true
    organKoristiTajnePodatke := true, organIzClana30 := o, provjeraIzvrsena := true, utvrdjenoDaNeIspunjava := true
    dozvolaOduzeta := true, odlukaKonacna := true, slicnoUpraznjenoMjesto := m, prihvataRaspored := true }

/-- Whether or not there is a similar vacant post, no treatment meets both consequences. -/
theorem clash (o m : Bool) (c : Postupanje) :
    ¬ ((c.prestaoRadniOdnos = true ∧ c.otpremnina = false) ∧ prekobrojnost (witness o m) c) := by
  intro ⟨⟨h1, h2⟩, _, h3, h4⟩
  cases m with
  | true =>
    have h := (h3 rfl rfl).2
    rw [h1] at h
    cases h
  | false =>
    have h := (h4 rfl).2
    rw [h2] at h
    cases h

/-- **Witness**: an official of a cantonal administration body that uses classified data; a new check finds a security
obstacle, the licence is withdrawn, the decision is final, and a similar vacant post exists. Čl. 52 tač. n ends the
employment; čl. 61 st. 1 has the person declared surplus and moved to that post. -/
theorem conflict : GenuineConflict kantonalni cl61 :=
  ⟨witness false true,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, clash _ _⟩,
    unsettled_of_order_ne (by simp [kantonalni, cl61, drzavniIzvor]) id id⟩

/-- Without a similar vacant post both laws end the employment, the state law with severance pay, čl. 54 without. (Were the
employment ended by tač. f instead of tač. n, čl. 54 would allow it; tač. n would then not be applied.) -/
theorem conflict_otpremnina :
    GenuineConflictAt kantonalni cl61 (witness false false) :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, clash _ _⟩,
    unsettled_of_order_ne (by simp [kantonalni, cl61, drzavniIzvor]) id id⟩

/-- The same against čl. 32 st. 4, in a body of čl. 30 st. 1. -/
theorem conflict_cl32 : GenuineConflict kantonalni cl32 :=
  ⟨witness true true,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, clash _ _⟩,
    unsettled_of_order_ne (by simp [kantonalni, cl32, drzavniIzvor]) id id⟩

/-- Control: before the decision is final, čl. 61 asks nothing yet. -/
theorem nema_sukoba_prije_konacnosti (s : Situation) (h : s.odlukaKonacna = false) : ¬ Collide kantonalni cl61 s := by
  intro ⟨_, hb, _⟩
  have : s.odlukaKonacna = true := hb.1.2.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih1425CrossCheck
