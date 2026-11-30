import 'package:flutter_test/flutter_test.dart';
import 'package:queueless_mobile/models/department.dart';
import 'package:queueless_mobile/models/queue.dart';
import 'package:queueless_mobile/models/queue_ticket.dart';
import 'package:queueless_mobile/models/service.dart';

void main() {
  group('Queue Engine Models Parsing Tests', () {
    test('Parses QueueTicket from JSON with active status', () {
      final json = {
        'ticket_id': 'tttttttt-tttt-tttt-tttt-tttttttttttt',
        'business_id': 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
        'queue_id': 'qqqqqqqq-qqqq-qqqq-qqqq-qqqqqqqqqqqq',
        'customer_id': 'cccccccc-cccc-cccc-cccc-cccccccccccc',
        'ticket_number': 'A-014',
        'position': 3,
        'status': 'waiting',
        'estimated_wait_minutes': 45,
        'waiting_ahead': 2,
        'counter_name': 'Desk 2',
        'hospital_name': 'St. Jude General Hospital',
        'queue_name': 'Emergency Triage',
        'joined_at': '2026-11-30T10:00:00.000Z',
      };

      final ticket = QueueTicket.fromJson(json);
      expect(ticket.ticketNumber, equals('A-014'));
      expect(ticket.status, equals(TicketStatus.waiting));
      expect(ticket.isActive, isTrue);
      expect(ticket.estimatedWaitMinutes, equals(45));
      expect(ticket.waitingAhead, equals(2));
      expect(ticket.hospitalName, equals('St. Jude General Hospital'));
    });

    test('Parses Department from JSON', () {
      final json = {
        'id': 'dddddddd-dddd-dddd-dddd-dddddddddddd',
        'business_id': 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
        'name': 'Cardiology',
        'description': 'Heart and vascular unit',
        'is_active': true,
      };

      final dept = Department.fromJson(json);
      expect(dept.name, equals('Cardiology'));
      expect(dept.isActive, isTrue);
    });

    test('Parses HospitalService from JSON', () {
      final json = {
        'id': 'ssssssss-ssss-ssss-ssss-ssssssssssss',
        'business_id': 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
        'department_id': 'dddddddd-dddd-dddd-dddd-dddddddddddd',
        'name': 'ECG Screening',
        'estimated_service_minutes': 20,
        'is_active': true,
      };

      final svc = HospitalService.fromJson(json);
      expect(svc.name, equals('ECG Screening'));
      expect(svc.estimatedServiceMinutes, equals(20));
    });

    test('Parses QueueModel from JSON', () {
      final json = {
        'id': 'qqqqqqqq-qqqq-qqqq-qqqq-qqqqqqqqqqqq',
        'business_id': 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
        'department_id': 'dddddddd-dddd-dddd-dddd-dddddddddddd',
        'service_id': 'ssssssss-ssss-ssss-ssss-ssssssssssss',
        'queue_name': 'Cardiology ECG Queue',
        'prefix': 'C',
        'current_ticket_number': 5,
        'daily_counter': 12,
        'average_service_minutes': 20,
        'status': 'active',
      };

      final queue = QueueModel.fromJson(json);
      expect(queue.queueName, equals('Cardiology ECG Queue'));
      expect(queue.prefix, equals('C'));
      expect(queue.isActive, isTrue);
    });
  });
}
