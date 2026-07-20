import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import 'domain/party/party.dart';
import 'domain/party/party_relationship.dart';
import 'domain/party/party_role.dart';
import 'domain/party/party_service.dart';

void main() => runApp(const PartyRegistryApp());

class PartyRegistryApp extends StatelessWidget {
  const PartyRegistryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const PartyListScreen(),
    );
  }
}

class PartyListScreen extends StatefulWidget {
  const PartyListScreen({super.key});

  @override
  State<PartyListScreen> createState() => _PartyListScreenState();
}

class _PartyListScreenState extends State<PartyListScreen> {
  final List<Party> _parties = [
    PersonParty(
      id: '1',
      name: 'Ada Lovelace',
      description: 'Engineer',
      roles: [
        PartyRole(
          id: 'role-1',
          partyId: '1',
          roleType: PartyRoleType.employee,
          statusType: PartyRoleStatus.active,
          fromDate: DateTime(2020, 1, 1),
        ),
      ],
    ),
    OrganizationParty(
      id: '2',
      name: 'Acme Holdings',
      description: 'Parent company',
      roles: [
        PartyRole(
          id: 'role-2',
          partyId: '2',
          roleType: PartyRoleType.partner,
          statusType: PartyRoleStatus.active,
          fromDate: DateTime(2021, 1, 1),
        ),
      ],
    ),
  ];

  final List<PartyRole> _roles = [
    PartyRole(
      id: 'role-1',
      partyId: '1',
      roleType: PartyRoleType.employee,
      statusType: PartyRoleStatus.active,
      fromDate: DateTime(2020, 1, 1),
    ),
    PartyRole(
      id: 'role-2',
      partyId: '2',
      roleType: PartyRoleType.partner,
      statusType: PartyRoleStatus.active,
      fromDate: DateTime(2021, 1, 1),
    ),
  ];

  final List<PartyRelationship> _relationships = [
    PartyRelationship(
      id: 'rel-1',
      fromPartyId: '2',
      toPartyId: '3',
      fromRoleId: 'role-2',
      toRoleId: 'role-3',
      relationshipType: PartyRelationshipType.parentOf,
      statusType: PartyRelationshipStatus.active,
      fromDate: DateTime(2022, 1, 1),
    ),
  ];

  late final PartyService _service = PartyService(
    parties: _parties,
    roles: _roles,
    relationships: _relationships,
  );

  void _deleteParty(Party party) {
    setState(() => _parties.removeWhere((p) => p.id == party.id));
  }

  Future<void> _navigateForm({Party? party}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PartyFormScreen(party: party)),
    );

    if (result == 'delete') {
      if (party != null) {
        _deleteParty(party);
      }
    } else if (result is Party) {
      setState(() {
        if (party == null) {
          _parties.add(result);
        } else {
          final index = _parties.indexWhere((p) => p.id == party.id);
          _parties[index] = result;
        }
      });
    }
  }

  Widget _buildPartySection(PartyType type) {
    final filtered = _parties.where((p) => p.type == type).toList();

    return ExpansionTile(
      title: Text(type == PartyType.person ? 'People' : 'Organizations'),
      leading: Icon(type == PartyType.person ? Icons.person : Icons.business),
      initiallyExpanded: true,
      children: filtered.map((party) {
        final activeRoles = _service.activeRolesForParty(
          party.id,
          asOf: DateTime.now(),
        );
        return Dismissible(
          key: Key(party.id),
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => _deleteParty(party),
          child: ListTile(
            title: Text(party.name),
            subtitle: Text(
              activeRoles.isEmpty
                  ? party.description
                  : '${party.description} • ${activeRoles.map((role) => role.roleType.name).join(', ')}',
            ),
            onTap: () => _navigateForm(party: party),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Party Registry')),
      body: ListView(
        children: [
          _buildPartySection(PartyType.person),
          _buildPartySection(PartyType.organization),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateForm(),
        label: const Text('Add'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}

class PartyFormScreen extends StatefulWidget {
  final Party? party;

  const PartyFormScreen({super.key, this.party});

  @override
  State<PartyFormScreen> createState() => _PartyFormScreenState();
}

class _PartyFormScreenState extends State<PartyFormScreen> {
  final _nameController = TextEditingController();
  final _detailController = TextEditingController();
  late PartyType _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.party?.type ?? PartyType.person;
    if (widget.party != null) {
      _nameController.text = widget.party!.name;
      _detailController.text = widget.party!.description;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.party == null ? 'Add Party' : 'Edit Party'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            DropdownButtonFormField<PartyType>(
              initialValue: _selectedType,
              items: PartyType.values
                  .map(
                    (type) =>
                        DropdownMenuItem(value: type, child: Text(type.name)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _selectedType = value!),
              decoration: const InputDecoration(labelText: 'Type'),
            ),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: _detailController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                if (widget.party != null)
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context, 'delete'),
                      child: const Text('Delete'),
                    ),
                  ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      final party = _selectedType == PartyType.organization
                          ? OrganizationParty(
                              id: widget.party?.id ?? const Uuid().v4(),
                              name: _nameController.text.trim(),
                              description: _detailController.text.trim(),
                            )
                          : PersonParty(
                              id: widget.party?.id ?? const Uuid().v4(),
                              name: _nameController.text.trim(),
                              description: _detailController.text.trim(),
                            );
                      Navigator.pop(context, party);
                    },
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
