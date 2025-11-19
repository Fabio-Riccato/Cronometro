# Cronometro – Stopwatch
Un cronometro realizzato con Flutter che utilizza gli stream per garantire precisione nel calcolo del tempo.


## Scelte di sviluppo:
* Utilizzo di un enum: L’utilizzo di un enum permette di mantenere il codice più leggibile aiutare a gestire la logica dei pulsanti.
* Uso di uno stream.periodic ch ogni 100ms emette un DateTime.now()
* Uso di DateTime: misura con pù precisione il tempo realmente trascorso tra un tick e l’altro.
Dunque per controllare quando sia effettivamente passato un secondo faccio la somma di tutte le differenze di tempi trascorsi tra l'ultimo tick e il tick corrente e ogni volta verifico se questa somma abbia superato di un secondo l'ultimo secondo passato
* Utilizzo di un secondo stream che riceverà un evento ogni secondo grazie allo stream tick.


