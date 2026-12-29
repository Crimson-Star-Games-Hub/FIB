class_name Market
## Càlcul de preus de compra i venda segons l'atribut Mercat negre.
##
## Model de mercat: el venedor **ven per sobre del valor** (comprar = pagar més
## del valor base) i **compra per sota del valor** (vendre = cobrar menys del
## valor base). La diferència és el marge del mercader.
##
## El Mercat negre (habilitat de negociació) millora tots dos preus: redueix el
## que pagues en comprar i augmenta el que cobres en vendre, però **mai** no es
## creuen: el preu de compra és superior al de venda (o igual quan tots dos són 1 Vaina).

## Corba de rendiments decreixents del Mercat negre.
const MARKET_SCALE := 50.0
## Quants cops el valor base paga un comprador sense cap Mercat negre.
const BUY_BASE_MULT := 1.5
## Reducció màxima (fraccional) del preu de compra amb Mercat negre alt.
const BUY_DISCOUNT_RANGE := 0.4
## Quants cops el valor base cobra un venedor sense cap Mercat negre.
const SELL_BASE_MULT := 0.5
## Bonificació màxima (fraccional) del preu de venda amb Mercat negre alt.
const SELL_BONUS_RANGE := 0.4


## Factor de mercat [0..1) a partir del Mercat negre. Rendiments decreixents.
static func market_factor(mercat: int) -> float:
	var m := clampf(float(mercat), 0.0, float(Attribute.MAX_VALUE))
	return m / (m + MARKET_SCALE)


## Multiplicador de preu en comprar (baixa amb el Mercat negre, sempre > 1.0).
static func buy_multiplier(mercat: int) -> float:
	return BUY_BASE_MULT - market_factor(mercat) * BUY_DISCOUNT_RANGE


## Multiplicador de preu en vendre (puja amb el Mercat negre, sempre < 1.0).
static func sell_multiplier(mercat: int) -> float:
	return SELL_BASE_MULT + market_factor(mercat) * SELL_BONUS_RANGE


## Preu que el venedor et cobra per comprar un objecte (>= 1 Vaina). Sempre
## queda per sobre del valor base: comprar costa més del que val l'objecte.
## `extra_mult` permet aplicar-hi talents (Regateig) sense canviar la corba.
static func buy_price(base_value: int, mercat: int, extra_mult: float = 1.0) -> int:
	return maxi(1, roundi(float(base_value) * buy_multiplier(mercat) * extra_mult))


## Límit del preu de venda: per sota del de compra perquè el mercader no perdi el
## marge, però mai 0 si l'objecte val alguna cosa. Amb un preu de compra d'1
## Vaina, compra i venda s'igualen: no s'hi guanya res revenent.
static func cap_sell_price(price: int, buy: int, base_value: int) -> int:
	return maxi(1 if base_value > 0 else 0, mini(price, buy - 1))


## Preu que el venedor et paga per vendre un objecte (0 només si no val res).
## `extra_mult` permet aplicar-hi talents (Regateig) sense canviar la corba.
static func sell_price(base_value: int, mercat: int, extra_mult: float = 1.0) -> int:
	var raw := maxi(0, roundi(float(base_value) * sell_multiplier(mercat) * extra_mult))
	return cap_sell_price(raw, buy_price(base_value, mercat), base_value)
