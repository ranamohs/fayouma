part of 'request_cubit.dart';

@immutable
abstract class RequestState {}

class RequestInitial extends RequestState {}

class RequestLoading extends RequestState {}

class RequestLoaded extends RequestState {
  final RequestDetailModel requestDetail;
  RequestLoaded(this.requestDetail);
}

class RequestError extends RequestState {
  final String message;
  RequestError(this.message);
}

class RequestActionLoading extends RequestState {}

class RequestActionSuccess extends RequestState {
  final String message;
  RequestActionSuccess(this.message);
}

class RequestActionError extends RequestState {
  final String message;
  RequestActionError(this.message);
}
