import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const Cronometro());
}

class Cronometro extends StatelessWidget {
  const Cronometro({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cronometro',
      theme: ThemeData(
        colorSchemeSeed: const Color.fromARGB(255, 183, 208, 230),
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      home: const CronometroPage(title: 'Cronometro'),
      debugShowCheckedModeBanner: false,
    );
  }
}

enum Stato { stopped, running, paused } //gestisco gli stati con un enum

class CronometroPage extends StatefulWidget {
  const CronometroPage({super.key, required this.title});

  final String title;


  @override
  State<CronometroPage> createState() => _CronometroPageState();
}

class _CronometroPageState extends State<CronometroPage> {
  // Stream principale che emette un tick (DateTime.now) ogni 100 ms
  late final Stream<DateTime> _tick;
  late final StreamSubscription<DateTime> _tickListener;

  // Stream secondario che emette il conteggio dei secondi dunque ogni 10 eventi dello stream tick
  final StreamController<int> _secondsController = StreamController<int>.broadcast();
  late final Stream<int> _seconds;

  Stato _stato = Stato.stopped;
  bool _isStarted = false;
  Duration _tempoPassato = Duration.zero;
  DateTime _lastTick = DateTime.now();
  int _secondoPassato = 0;

  @override
  void initState() {
    super.initState();

    _seconds = _secondsController.stream;

    // Stream che emette ogni 100 ms il tempo attuale
    _tick = Stream<DateTime>.periodic(Duration(milliseconds: 100),(_) => DateTime.now());

    // Ascolta il tickStream e aggiorna il tempo effettivo
    _tickListener = _tick.listen((now) {
      if (_stato == Stato.running) {
        //misura quanto tempo è effettivamente passato dall'ultimo tick (0,1s) con più precisione
        Duration diff = now.difference(_lastTick);
        _tempoPassato += diff; //somma tutto il tempo effettivamente passato tra ogni tick
        _lastTick = now;
        int currentSecond = _tempoPassato.inSeconds; //(se non è ancora passato un secondo currentSecond è = 0)
        if (currentSecond > _secondoPassato) { //se è passato un secondo in più rispetto all'ultimo secondo passato, aggiungoo  un evento su secods
          _secondoPassato = currentSecond;
          _secondsController.add(currentSecond);
        }

        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tickListener.cancel();
    _secondsController.close();
    super.dispose();
  }

  void _start() {
    setState(() {
      //imposto lo stato a running, tempo passato dallo start a 0, imposto lastTick a now (il momento in cui fa partire l'applicazione non è lo steso in cui si preme start)
      _isStarted = true;
      _tempoPassato = Duration.zero;
      _lastTick = DateTime.now();
      _secondoPassato = 0;
      _stato = Stato.running;
      _secondsController.add(0);
    });
  }

  void _pause(){
    //stato pausa
    setState(() => _stato = Stato.paused); //mi serve per ignorare tutti i tick da quando lo stato è paused
  } 

  void _resume() {
    setState(() {
      _lastTick = DateTime.now(); //imposto l'ultimo tick ad adesso (anche se ignoro alcun milisecondi)
      _stato = Stato.running; //ricomincio ad ascoltare i tick
    });
  }

  void _stop() {
    setState(() {
      _stato = Stato.stopped;
      _tempoPassato = Duration.zero;
      _lastTick = DateTime.now();
      _secondoPassato = 0;
      _secondsController.add(0);
      _isStarted = false;
      //riporto il timer a 0
    });
  }

  String _format(Duration d) {
    String minutes;
    String seconds;
    if(d.inMinutes <10){
      minutes = "0${(d.inMinutes%60).toString()}";
    }else{
      minutes = (d.inMinutes%60).toString();
    }
    if(d.inSeconds <10){
      seconds = "0${(d.inSeconds%60).toString()}";
    }else{
      seconds = (d.inSeconds%60).toString();
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:Colors.white,
      appBar: AppBar(
        title: const Text('Cronometro'),
        backgroundColor: Colors.amber,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Display del tempo
            Text(
              _format(_tempoPassato),
              style: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 40),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                //bottone start stop reset
                IconButton(
                  onPressed: () {
                    if (_stato == Stato.stopped) {
                      _start();        // START
                    } else if (_stato == Stato.running) {
                      _stop();         // STOP
                    } else if (_stato == Stato.paused) {
                      _stop();         // RESET
                    }
                  },
                  iconSize: 60,
                  color: Colors.blue,
                  icon: Icon(
                    _stato == Stato.stopped
                        ? Icons.play_arrow        // START
                        : _stato == Stato.running
                            ? Icons.stop          // STOP
                            : Icons.refresh,      // RESET
                  ),
                ),

                const SizedBox(width: 40),

                //bottone pause resume
                IconButton(
                  onPressed: _stato == Stato.stopped
                      ? null                       // disabilitato se cronometro non avviato
                      : (_stato == Stato.running
                          ? _pause                 // PAUSE
                          : _resume),              // RESUME
                  iconSize: 60,
                  color: Colors.orange,
                  disabledColor: Colors.grey,
                  icon: Icon(
                    _stato == Stato.running
                        ? Icons.pause              // PAUSE
                        : Icons.play_arrow,        // RESUME
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}