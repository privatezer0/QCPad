"""Native grid exchange regression checks; no USB device is opened."""
import sys,pathlib,threading,types,unittest
from unittest.mock import patch
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parents[1]));sys.path.insert(0,"third_party/pyquadcortex")
class MoveTransactions(unittest.TestCase):
 def engine(self,full=False):
  from companion.backend import Backend
  from pyquadcortex.protocol.proto import Preset_pb2 as bp
  b=Backend.__new__(Backend);b.lock=threading.RLock();b.snapshot={'connected':True};b.preset=bp.BinaryPreset()
  for r in range(4):
   row=b.preset.chains.add();row.row=r
   for c in range(8):
    m=row.models.add();m.column=c
    if full or r==0 and c in (0,1):
     m.hash=100+c;param=m.params.add();param.expression=1;param.expression_min=.1;param.expression_max=.9;param.scene_mode=True
     for scene in range(8):param.param_values.add().float_value=(r*8+c+scene)/40
  for col in (0,1):
   assignment=b.preset.stomp_mode_assignments.add();assignment.row=0;assignment.column=col;assignment.stomp_index=col+2
  b.calls=[]
  def move(start,end):
   self.assertFalse(Backend.model_at(b.preset,end.row,end.column).hash,'Never drop onto an occupied slot')
   b.calls.append((start.row,start.column,end.row,end.column))
   source=Backend.model_at(b.preset,start.row,start.column);target=Backend.model_at(b.preset,end.row,end.column)
   target.CopyFrom(source);target.column=end.column;source.Clear();source.column=start.column
   for assignment in b.preset.stomp_mode_assignments:
    if (assignment.row,assignment.column)==(start.row,start.column):assignment.row=end.row;assignment.column=end.column
  def exchange(message):
   from pyquadcortex.protocol.proto import ProductionAutomation_pb2 as pa
   self.assertIsInstance(message,pa.GridMoveMessage);self.assertEqual(len(message.move),2)
   first,second=message.move;self.assertTrue(first.is_drop);self.assertFalse(second.is_drop)
   self.assertEqual((first.from_row,first.from_col),(second.to_row,second.to_col));self.assertEqual((first.to_row,first.to_col),(second.from_row,second.from_col))
   b.calls.append(message)
   a=Backend.model_at(b.preset,first.from_row,first.from_col);z=Backend.model_at(b.preset,first.to_row,first.to_col);saved=type(a)();saved.CopyFrom(a)
   a.CopyFrom(z);a.column=first.from_col;z.CopyFrom(saved);z.column=first.to_col
   for assignment in b.preset.stomp_mode_assignments:
    key=(assignment.row,assignment.column)
    if key==(first.from_row,first.from_col):assignment.row=first.to_row;assignment.column=first.to_col
    elif key==(first.to_row,first.to_col):assignment.row=first.from_row;assignment.column=first.from_col
  b.q=types.SimpleNamespace(move_block=move,_t=types.SimpleNamespace(send=exchange));b.refresh=lambda:None
  return b
 def test_occupied_swap_preserves_parameters_and_both_models(self):
  b=self.engine();before=b.model_signatures(b.preset)
  b.command(dict(action='move',row=0,col=0,toRow=0,toCol=1),fresh_context=True)
  self.assertEqual(len(b.calls),1);self.assertEqual(b.model_at(b.preset,0,1).hash,100);self.assertEqual(b.model_at(b.preset,0,0).hash,101);self.assertEqual(before,b.model_signatures(b.preset))
 def test_empty_move_needs_one_native_command(self):
  b=self.engine();b.command(dict(action='move',row=0,col=0,toRow=0,toCol=5),fresh_context=True)
  self.assertEqual(b.calls,[(0,0,0,5)])
 def test_all_32_cells_full_swap_preserves_scene_expression_data(self):
  b=self.engine(full=True);before=b.model_signatures(b.preset)
  b.command(dict(action='move',row=0,col=0,toRow=0,toCol=7),fresh_context=True)
  self.assertEqual(len(b.calls),1);self.assertEqual(before,b.model_signatures(b.preset));self.assertEqual(b.model_at(b.preset,0,0).hash,107)
 def test_identical_model_ids_in_full_row_keep_distinct_settings(self):
  b=self.engine(full=True);left=b.model_at(b.preset,0,0);right=b.model_at(b.preset,0,1);right.hash=left.hash
  a,z=b.model_signature(left),b.model_signature(right)
  b.command(dict(action='move',row=0,col=0,toRow=0,toCol=1),fresh_context=True)
  self.assertEqual(b.model_signature(b.model_at(b.preset,0,0)),z);self.assertEqual(b.model_signature(b.model_at(b.preset,0,1)),a)
 def test_cross_row_still_uses_qualified_empty_cell_sequence(self):
  b=self.engine();b.model_at(b.preset,2,1).CopyFrom(b.model_at(b.preset,0,1));b.model_at(b.preset,2,1).column=1
  before=b.model_signatures(b.preset);b.command(dict(action='move',row=0,col=0,toRow=2,toCol=1),fresh_context=True)
  self.assertEqual(len(b.calls),3);self.assertEqual(before,b.model_signatures(b.preset))
 def test_crossing_two_full_rows_rejects_before_any_write(self):
  b=self.engine(full=True)
  with self.assertRaisesRegex(ValueError,'different full rows'):b.command(dict(action='move',row=0,col=0,toRow=2,toCol=1),fresh_context=True)
  self.assertEqual(b.calls,[])
 def test_unconfirmed_swap_is_sent_once_without_recreation(self):
  b=self.engine();b.q._t.send=lambda message:b.calls.append(message)
  with patch('companion.backend.time.monotonic',side_effect=[0,3]):
   with self.assertRaisesRegex(RuntimeError,'not be confirmed'):b.command(dict(action='move',row=0,col=0,toRow=0,toCol=1),fresh_context=True)
  self.assertEqual(len(b.calls),1)
 def test_swap_with_changed_settings_is_rejected_even_when_counts_match(self):
  b=self.engine();send=b.q._t.send
  def corrupt(message):send(message);b.model_at(b.preset,0,1).params[0].param_values[7].float_value=.999
  b.q._t.send=corrupt
  with patch('companion.backend.time.monotonic',side_effect=[0,3]):
   with self.assertRaisesRegex(RuntimeError,'not be confirmed'):b.command(dict(action='move',row=0,col=0,toRow=0,toCol=1),fresh_context=True)
  self.assertEqual(len(b.calls),1)
