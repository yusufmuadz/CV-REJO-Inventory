import 'package:cv_rejo/core/result/result_custom.dart';
import 'package:cv_rejo/features/ending_order/domain/params/post_ending_order_param.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/middlewares/app_role.dart';
import '../../../list_order/data/datasource/list_order_remote_datasource.dart';
import '../../../list_order/domain/params/get_rit_param.dart';
import '../../../rit_information/domain/params/trouble_rit_param.dart';
import '../../domain/entities/ending_order_entity.dart';
import '../../domain/entities/payment_method_entity.dart';
import '../../domain/repositories/ending_order_repository.dart';
import '../../presentation/controllers/enums/enum_button.dart';
import '../datasource/ending_order_remote_datasource.dart';

class EndingOrderRepositoryImpl implements EndingOrderRepository {
  EndingOrderRemoteDataSource dataSource;
  ListOrderRemoteDataSource listOrderDataSource;

  EndingOrderRepositoryImpl(this.dataSource, this.listOrderDataSource);

  @override
  Future<ResultCustom<Failure, EndingOrderEntity>> postEndingOrder(
    ParamsEndingOrder params,
  ) async {
    try {
      final response = await dataSource.postEndingOrder(params);

      if (response.error == null) {
        String totalPoPendingCheck2 = '-1';
        String totalPoPendingLoader = '-1';

        if (AppRole.isChecker2 && params.statusChecker2 != 'completed') {
          final rit = GetStorage().read('city');
          final dateRIT = GetStorage().read('tanggalRit');
          final isRitToday = GetStorage().read('isRitToday') ?? false;

          final responseRit = await listOrderDataSource.getRit(
            ParamGetRIT(search: rit, isPastRit: !isRitToday, date: dateRIT),
          );

          final data = responseRit.data;

          if (data != null) {
            final dataTransaction = data.transaction;

            if (dataTransaction != null) {
              totalPoPendingCheck2 = dataTransaction.first.poPendingCheck2;
              totalPoPendingLoader = dataTransaction.first.poPendingLoader;
              // totalPo = dataTransaction.first.poPendingDelivery;
            }
          }

          // debugPrint('totalPO EndingOrder: $totalPo');
        }

        return Success(
          EndingOrderEntity(
            totalPoPendingCheck2: totalPoPendingCheck2, // totalPO: '0',
            totalPoPendingLoader: totalPoPendingLoader,
            list: [],
          ),
          '',
        );
      }
      return ErrorResult(message: response.error!);
    } catch (e) {
      return ErrorResult(message: e.toString());
    }
  }

  @override
  Future<ResultCustom<Failure, EndingOrderEntity>> pendingOrder(
    ParamsEndingOrder params,
  ) async {
    try {
      final response = await dataSource.pendingOrder(params);

      if (response.error == null) {
        return Success(EndingOrderEntity(list: []), '');
      }
      return ErrorResult(message: response.error!);
    } catch (e) {
      return ErrorResult(message: e.toString());
    }
  }

  @override
  Future<ResultCustom<Failure, EndingOrderEntity>> pendingOrderDriver(
    ParamsTroubleRIT params,
  ) async {
    try {
      final response = await dataSource.pendingOrderDriver(params);

      if (response.error == null) {
        return Success(EndingOrderEntity(list: []), '');
      }
      return ErrorResult(message: response.error!);
    } catch (e) {
      return ErrorResult(message: e.toString());
    }
  }

  @override
  Future<ResultCustom<Failure, EndingOrderEntity>> arriveDriver(
    ParamsEndingOrder params,
    EnumButtonEndingOrder statusButton,
  ) async {
    try {
      // 1. Kasus: Simpan PO Saja
      if (statusButton == EnumButtonEndingOrder.savePO) {
        final res = await dataSource.firstArriveCustomer(params);

        if (res.status == false || res.error != null) {
          return ErrorResult(message: res.error!);
        }

        return Success(EndingOrderEntity(), '');
      }

      // 2. Kasus: Proses Lengkap (All Item, Image, Payment)
      final resAllItem = await dataSource.arriveAllItem(params);
      if (resAllItem.status == false ||
          (resAllItem.error != null &&
              resAllItem.error != 'Foto sudah diupload.')) {
        return ErrorResult(message: resAllItem.error!);
      }

      final resImage = await dataSource.arriveImageHandover(params);
      if (resImage.status == false || resImage.error != null) {
        return ErrorResult(message: resImage.error!);
      }

      if (params.paymentNominal != null) {
        final resPayment = await dataSource.arrivePaymentCustomer(params);
        if (resPayment.status == false || resPayment.error != null) {
          return ErrorResult(message: resPayment.error!);
        }
      }

      // 3. Jika semua berhasil
      return Success(
        EndingOrderEntity(totalPoPendingCheck2: '0', list: []),
        '', // Pertimbangkan untuk mengisi pesan sukses yang bermakna, atau null jika tidak perlu
      );
    } catch (e) {
      // Disarankan menambahkan logging untuk debugging
      // debugPrint('arriveDriver Exception: $e');
      return ErrorResult(message: e.toString());
    }
  }

  @override
  Future<ResultCustom<Failure, EndingOrderEntity>> firstArriveCollector(
    ParamsEndingOrder params,
  ) async {
    try {
      final res = await dataSource.firstArriveCollector(params);

      if (res.status == false || res.error != null) {
        return ErrorResult(message: res.error!);
      }

      return Success(EndingOrderEntity(), '');
    } catch (e) {
      return ErrorResult(message: e.toString());
    }
  }

  @override
  Future<ResultCustom<Failure, EndingOrderEntity>> paymentCollector(
    ParamsEndingOrder params,
  ) async {
    try {
      final res = await dataSource.paymentCollector(params);

      if (res.status == false || res.error != null) {
        return ErrorResult(message: res.error!);
      }

      return Success(EndingOrderEntity(), '');
    } catch (e) {
      return ErrorResult(message: e.toString());
    }
  }

  @override
  Future<ResultCustom<Failure, List<PaymentMethodEntity>>>
  getPaymentMethod() async {
    try {
      final res = await dataSource.getPaymentMethod();

      if (res.status == false) {
        return ErrorResult(message: res.message ?? 'Error Get Payment Method');
      }

      return Success(res.data!.toEntity(), '');
    } catch (e) {
      return ErrorResult(message: e.toString());
    }
  }
}
