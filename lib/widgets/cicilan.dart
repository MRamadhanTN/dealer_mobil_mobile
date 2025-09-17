import 'package:flutter/material.dart';
import 'package:m_victory_auto/models/paket_model.dart';

class ParentPage extends StatefulWidget {
  @override
  _ParentPageState createState() => _ParentPageState();
}

class _ParentPageState extends State<ParentPage> {
  PaketModel? _selectedPaket; // This is where the state is stored
  List<PaketModel> _paketList = []; // Your list of packages

  @override
  void initState() {
    super.initState();
    // Initialize your paketList here
  }

  void showPopupCicil() {
    showModalBottomSheet<PaketModel>(
      // Add this type parameter
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25.0))),
      builder: (BuildContext context) {
        PaketModel? localSelectedPaket = _selectedPaket; // Use the parent state as the initial value
        // ... the rest of your builder code
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ... your existing widgets
                  DropdownButton<PaketModel>(
                    isExpanded: true,
                    value: localSelectedPaket,
                    hint: Text("Pilih kode paket"),
                    onChanged: (PaketModel? newValue) {
                      setModalState(() {
                        localSelectedPaket = newValue;
                      });
                    },
                    items:
                        _paketList.map<DropdownMenuItem<PaketModel>>((PaketModel paket) {
                          return DropdownMenuItem<PaketModel>(value: paket, child: Text(paket.kodePaket));
                        }).toList(),
                  ),
                  if (localSelectedPaket != null) ...[
                    SizedBox(height: 20),
                    Text("Detail Paket", style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    Text("Uang Muka: ${localSelectedPaket!.uangMuka}"),
                    Text("Jumlah Cicilan: ${localSelectedPaket!.jumlahCicilan}"),
                    Text("Bunga: ${localSelectedPaket!.bunga}%"),
                  ],
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed:
                        localSelectedPaket != null
                            ? () {
                              Navigator.pop(context, localSelectedPaket); // Pop the value back
                            }
                            : null,
                    child: Text("Cicil Sekarang"),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).then((PaketModel? selectedValue) {
      // This .then() block is the key part
      if (selectedValue != null) {
        setState(() {
          _selectedPaket = selectedValue; // Update the parent state
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Parent Page")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_selectedPaket != null) ...[Text("Paket yang Dipilih: ${_selectedPaket!.kodePaket}")],
            ElevatedButton(onPressed: showPopupCicil, child: Text("Buka Pop-up Cicil")),
          ],
        ),
      ),
    );
  }
}
