from rest_framework import viewsets
from .models import Hotel, RoomType, Booking
from .serializers import HotelSerializer, RoomTypeSerializer, BookingSerializer

class HotelViewSet(viewsets.ModelViewSet):
    queryset = Hotel.objects.all().order_by('name')
    serializer_class = HotelSerializer

class RoomTypeViewSet(viewsets.ModelViewSet):
    queryset = RoomType.objects.all()
    serializer_class = RoomTypeSerializer

class BookingViewSet(viewsets.ModelViewSet):
    queryset = Booking.objects.all().order_by('-created_at') # เรียงจากใหม่ไปเก่า
    serializer_class = BookingSerializer