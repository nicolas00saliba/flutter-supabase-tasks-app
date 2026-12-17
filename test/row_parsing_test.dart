import 'package:flutter_supabase_tasks/data/supabase/row_parsing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('embedded counts accept list and map shapes', () {
    expect(
      embeddedCount([
        {'count': 3},
      ]),
      3,
    );
    expect(embeddedCount({'count': 8}), 8);
    expect(embeddedCount(null), 0);
    expect(embeddedCount(<Object>[]), 0);
  });

  test('organization rows keep membership counts', () {
    final organization = organizationFromRow({
      'id': 'org_northwind',
      'name': 'Northwind Studio',
      'summary': 'Product studio',
      'detail': 'Spring launch',
      'projects': [
        {'count': 3},
      ],
      'tasks': {'count': 8},
    });

    expect(organization.name, 'Northwind Studio');
    expect(organization.projectCount, 3);
    expect(organization.taskCount, 8);
  });
}
