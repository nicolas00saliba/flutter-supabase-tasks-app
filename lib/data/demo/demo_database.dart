import '../../domain/models/organization.dart';
import '../../domain/models/project.dart';
import '../../domain/models/task_item.dart';

/// Stable ids for the sample workspaces. Safe to reference from tests.
abstract final class DemoIds {
  static const northwind = 'org_northwind';
  static const harbor = 'org_harbor';
  static const lumen = 'org_lumen';

  static const brand = 'proj_brand';
  static const site = 'proj_site';
  static const film = 'proj_film';
  static const vendor = 'proj_vendor';
  static const kickoff = 'proj_kickoff';
  static const series = 'proj_series';
  static const venue = 'proj_venue';

  static const hero = 'task_hero';
}

class DemoDatabase {
  DemoDatabase({
    required this.organizations,
    required this.projects,
    required this.tasks,
    this.sequence = 100,
  });

  final List<Organization> organizations;
  final List<Project> projects;
  final List<TaskItem> tasks;
  int sequence;

  factory DemoDatabase.seed() {
    return DemoDatabase(
      organizations: [..._organizations],
      projects: [..._projects],
      tasks: [..._tasks],
    );
  }
}

const _organizations = <Organization>[
  Organization(
    id: DemoIds.northwind,
    name: 'Northwind Studio',
    summary: 'Product studio',
    detail: 'Brand, site, and film for the spring launch.',
    projectCount: 0,
    taskCount: 0,
  ),
  Organization(
    id: DemoIds.harbor,
    name: 'Harbor & Co.',
    summary: 'Operations consultancy',
    detail: 'Vendor review and the kickoff kit for a retained client.',
    projectCount: 0,
    taskCount: 0,
  ),
  Organization(
    id: DemoIds.lumen,
    name: 'Lumen Field',
    summary: 'Live programs',
    detail: 'Summer series planning and the venue desk.',
    projectCount: 0,
    taskCount: 0,
  ),
];

const _projects = <Project>[
  Project(
    id: DemoIds.brand,
    organizationId: DemoIds.northwind,
    name: 'Brand refresh',
  ),
  Project(
    id: DemoIds.site,
    organizationId: DemoIds.northwind,
    name: 'Marketing site',
  ),
  Project(
    id: DemoIds.film,
    organizationId: DemoIds.northwind,
    name: 'Film room',
  ),
  Project(
    id: DemoIds.vendor,
    organizationId: DemoIds.harbor,
    name: 'Vendor review',
  ),
  Project(
    id: DemoIds.kickoff,
    organizationId: DemoIds.harbor,
    name: 'Kickoff kit',
  ),
  Project(
    id: DemoIds.series,
    organizationId: DemoIds.lumen,
    name: 'Summer series',
  ),
  Project(id: DemoIds.venue, organizationId: DemoIds.lumen, name: 'Venue desk'),
];

final _tasks = <TaskItem>[
  TaskItem(
    id: DemoIds.hero,
    organizationId: DemoIds.northwind,
    projectId: DemoIds.site,
    title: 'Rewrite the homepage hero',
    description: 'Twelve words or fewer. Lead with the spring launch, not the company history.',
    status: TaskStatus.todo,
    priority: TaskPriority.high,
    updatedAt: DateTime.utc(2026, 12, 16, 15),
  ),
  TaskItem(
    id: 'task_one_pager',
    organizationId: DemoIds.northwind,
    projectId: DemoIds.brand,
    title: 'Draft the partner one-pager',
    description:
        'One page for the two studios we want to work with this quarter.',
    status: TaskStatus.todo,
    priority: TaskPriority.medium,
    updatedAt: DateTime.utc(2026, 12, 14, 11),
  ),
  TaskItem(
    id: 'task_contrast',
    organizationId: DemoIds.northwind,
    projectId: DemoIds.site,
    title: 'Audit contrast on the nav',
    description: 'The translucent header sits on photography. Target WCAG AA for the links.',
    status: TaskStatus.todo,
    priority: TaskPriority.medium,
    updatedAt: DateTime.utc(2026, 12, 12, 9),
  ),
  TaskItem(
    id: 'task_lookbook',
    organizationId: DemoIds.northwind,
    projectId: DemoIds.brand,
    title: 'Art-direct the spring lookbook',
    description: 'Eight frames. Hold the palette to ink, sand, and acid lime.',
    status: TaskStatus.inProgress,
    priority: TaskPriority.high,
    updatedAt: DateTime.utc(2026, 12, 16, 18),
  ),
  TaskItem(
    id: 'task_film',
    organizationId: DemoIds.northwind,
    projectId: DemoIds.film,
    title: 'Cut the product film to 30s',
    description: 'Open on the object, not the logo. End on the launch date.',
    status: TaskStatus.inProgress,
    priority: TaskPriority.high,
    updatedAt: DateTime.utc(2026, 12, 15, 16),
  ),
  TaskItem(
    id: 'task_social',
    organizationId: DemoIds.northwind,
    projectId: DemoIds.film,
    title: 'Storyboard the social cutdowns',
    description:
        'Three 9:16 cuts. Each one has to stand alone with the sound off.',
    status: TaskStatus.inProgress,
    priority: TaskPriority.medium,
    updatedAt: DateTime.utc(2026, 12, 11, 13),
  ),
  TaskItem(
    id: 'task_licenses',
    organizationId: DemoIds.northwind,
    projectId: DemoIds.brand,
    title: 'File the type licenses',
    description: 'Record the open-font files shipped with the marketing site.',
    status: TaskStatus.done,
    priority: TaskPriority.low,
    updatedAt: DateTime.utc(2026, 12, 10, 17),
  ),
  TaskItem(
    id: 'task_landing',
    organizationId: DemoIds.northwind,
    projectId: DemoIds.site,
    title: 'Retire the 2024 landing page',
    description:
        'Redirect /launch-2024 to the new homepage and drop the old assets.',
    status: TaskStatus.done,
    priority: TaskPriority.low,
    updatedAt: DateTime.utc(2026, 12, 8, 12),
  ),
  TaskItem(
    id: 'task_vendors',
    organizationId: DemoIds.harbor,
    projectId: DemoIds.vendor,
    title: 'Confirm the vendor shortlist',
    description: 'Three printers, two freight partners. Drop anyone who missed the sample deadline.',
    status: TaskStatus.todo,
    priority: TaskPriority.high,
    updatedAt: DateTime.utc(2026, 12, 15, 10),
  ),
  TaskItem(
    id: 'task_freight',
    organizationId: DemoIds.harbor,
    projectId: DemoIds.vendor,
    title: 'Price the rush freight lane',
    description:
        'Compare the two overnight options before Thursday\'s client call.',
    status: TaskStatus.todo,
    priority: TaskPriority.medium,
    updatedAt: DateTime.utc(2026, 12, 13, 9),
  ),
  TaskItem(
    id: 'task_agenda',
    organizationId: DemoIds.harbor,
    projectId: DemoIds.kickoff,
    title: 'Draft the kickoff agenda',
    description: 'Ninety minutes. Decisions first, introductions last.',
    status: TaskStatus.inProgress,
    priority: TaskPriority.medium,
    updatedAt: DateTime.utc(2026, 12, 16, 8),
  ),
  TaskItem(
    id: 'task_approval',
    organizationId: DemoIds.harbor,
    projectId: DemoIds.kickoff,
    title: 'Map the approval chain',
    description: 'Who can sign under 10k, and who has to see a contract twice.',
    status: TaskStatus.inProgress,
    priority: TaskPriority.high,
    updatedAt: DateTime.utc(2026, 12, 14, 15),
  ),
  TaskItem(
    id: 'task_retainer',
    organizationId: DemoIds.harbor,
    projectId: DemoIds.vendor,
    title: 'Archive the 2024 retainer',
    description: 'Move the closed statement of work into the archive and freeze the folder.',
    status: TaskStatus.done,
    priority: TaskPriority.low,
    updatedAt: DateTime.utc(2026, 12, 9, 11),
  ),
  TaskItem(
    id: 'task_dates',
    organizationId: DemoIds.lumen,
    projectId: DemoIds.series,
    title: 'Lock the riverside dates',
    description: 'Hold two Fridays in June and release the backup Sunday.',
    status: TaskStatus.todo,
    priority: TaskPriority.high,
    updatedAt: DateTime.utc(2026, 12, 16, 12),
  ),
  TaskItem(
    id: 'task_run_of_show',
    organizationId: DemoIds.lumen,
    projectId: DemoIds.series,
    title: 'Publish the run of show',
    description: 'Cue order for doors, soundcheck, and the late set.',
    status: TaskStatus.todo,
    priority: TaskPriority.low,
    updatedAt: DateTime.utc(2026, 12, 12, 14),
  ),
  TaskItem(
    id: 'task_stage',
    organizationId: DemoIds.lumen,
    projectId: DemoIds.venue,
    title: 'Brief the stage vendor',
    description: 'Send the plot, the power draw, and the load-in window.',
    status: TaskStatus.inProgress,
    priority: TaskPriority.medium,
    updatedAt: DateTime.utc(2026, 12, 15, 18),
  ),
  TaskItem(
    id: 'task_debrief',
    organizationId: DemoIds.lumen,
    projectId: DemoIds.venue,
    title: 'Close the winter debrief',
    description:
        'File the notes and the budget variance before the year turns.',
    status: TaskStatus.done,
    priority: TaskPriority.low,
    updatedAt: DateTime.utc(2026, 12, 7, 16),
  ),
];
